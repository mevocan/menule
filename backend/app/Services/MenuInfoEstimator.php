<?php

namespace App\Services;

use App\Models\Item;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\RequestException;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Validator;
use UnexpectedValueException;

/**
 * Ürün adı ve açıklamasından içindekiler, alerjen ve kalori TAHMİNİ üretir.
 * Sonuç her zaman taslaktır (items.info_draft): sahip onaylayana kadar müşteriye gösterilmez.
 */
class MenuInfoEstimator
{
    private const PROMPT = <<<'TXT'
        Aşağıda bir Türkiye restoranının menüsündeki ürünler var (JSON). Her ürün için, Türkiye'de bu ürünün en yaygın tarifine göre tahmin yap:

        - ingredients: Ana bileşenler, virgülle ayrılmış kısa liste, Türkçe, en fazla 12 bileşen ("Kırmızı mercimek, soğan, havuç, tereyağı, un, tuz, pul biber"). Ürün adı ve açıklamada yazanları mutlaka dahil et.
        - allergens: Bu bileşenlerdeki alerjenler, yalnızca şu anahtarlardan: gluten (buğday, arpa, çavdar, yulaf), kabuklu (karides, yengeç), yumurta, balik, yer_fistigi, soya, sut (süt ve süt ürünleri, tereyağı, peynir, yoğurt), sert_kabuklu (ceviz, fındık, antep fıstığı, badem, kaju), kereviz, hardal, susam, sulfit (şarap, kuru meyve), aci_bakla, yumusakca (midye, kalamar, ahtapot). Alerjen yoksa boş liste.
        - calories: Bir porsiyon için yaklaşık enerji, kcal, tam sayı. İçecekler için bir bardak/şişe.

        Kurallar:
        - Bu bir tahmindir, işletme kontrol edecek. Şüpheli durumlarda alerjeni dahil et (lavaş, ekmek, pide, un, galeta → gluten; tereyağı, yoğurt, peynir → sut).
        - Yiyecek veya içecek olmayan bir satırsa ingredients: null, allergens: [], calories: null.
        - Her ürün için verilen id'yi aynen döndür, hiçbir ürünü atlama.
        TXT;

    /**
     * @param  array<int, array{id: int, name: string, description: ?string, category: string}>  $items
     * @return array<int, array{id: int, ingredients: ?string, allergens: string[], calories: ?int}>
     */
    public function estimate(array $items): array
    {
        $ids = array_column($items, 'id');
        $content = self::PROMPT."\n\nÜrünler:\n".json_encode($items, JSON_UNESCAPED_UNICODE);

        $lastError = null;

        for ($attempt = 1; $attempt <= 2; $attempt++) {
            try {
                return $this->validate($this->request($content), $ids);
            } catch (UnexpectedValueException $e) {
                $lastError = $e;
                Log::warning('MenuInfoEstimator geçersiz yanıt', ['attempt' => $attempt, 'error' => $e->getMessage()]);
            }
        }

        throw $lastError;
    }

    private function request(string $content): array
    {
        $response = Http::withHeaders([
            'x-api-key' => config('services.anthropic.key'),
            'anthropic-version' => '2026-10-21',
        ])
            ->timeout(120)
            ->retry(3, 2000, fn ($e) => $e instanceof ConnectionException
                || ($e instanceof RequestException && in_array($e->response->status(), [429, 500, 502, 503, 504, 529], true)))
            ->post('https://api.anthropic.com/v1/messages', [
                'model' => config('services.anthropic.menu_reader_model'),
                'max_tokens' => 16000,
                'output_config' => [
                    'effort' => 'low',
                    'format' => ['type' => 'json_schema', 'schema' => $this->schema()],
                ],
                'messages' => [['role' => 'user', 'content' => $content]],
            ])
            ->throw()
            ->json();

        Log::info('MenuInfoEstimator kullanım', $response['usage'] ?? []);

        $stopReason = $response['stop_reason'] ?? null;

        if ($stopReason !== 'end_turn') {
            throw new UnexpectedValueException("Beklenmeyen stop_reason: {$stopReason}");
        }

        $text = collect($response['content'] ?? [])->firstWhere('type', 'text')['text'] ?? null;
        $data = $text === null ? null : json_decode($text, true);

        if (! is_array($data)) {
            throw new UnexpectedValueException('Yanıt JSON değil.');
        }

        return $data;
    }

    /** @param  int[]  $ids */
    private function validate(array $data, array $ids): array
    {
        $validator = Validator::make($data, [
            'items' => ['present', 'array'],
            'items.*.id' => ['required', 'integer'],
            'items.*.ingredients' => ['present', 'nullable', 'string', 'max:1000'],
            'items.*.allergens' => ['present', 'array'],
            'items.*.allergens.*' => ['string', 'distinct', 'in:'.implode(',', Item::ALLERGENS)],
            'items.*.calories' => ['present', 'nullable', 'integer', 'min:0', 'max:'.Item::MAX_CALORIES],
        ]);

        if ($validator->fails()) {
            throw new UnexpectedValueException($validator->errors()->first());
        }

        $returned = array_column($data['items'], 'id');
        sort($returned);
        sort($ids);

        if ($returned !== $ids) {
            throw new UnexpectedValueException('Ürün listesi eksik ya da fazla döndü.');
        }

        return $data['items'];
    }

    private function schema(): array
    {
        $nullable = fn (string $type) => ['anyOf' => [['type' => $type], ['type' => 'null']]];

        return [
            'type' => 'object',
            'additionalProperties' => false,
            'required' => ['items'],
            'properties' => [
                'items' => [
                    'type' => 'array',
                    'items' => [
                        'type' => 'object',
                        'additionalProperties' => false,
                        'required' => ['id', 'ingredients', 'allergens', 'calories'],
                        'properties' => [
                            'id' => ['type' => 'integer'],
                            'ingredients' => $nullable('string'),
                            'allergens' => ['type' => 'array', 'items' => ['type' => 'string', 'enum' => Item::ALLERGENS]],
                            'calories' => $nullable('integer'),
                        ],
                    ],
                ],
            ],
        ];
    }
}
