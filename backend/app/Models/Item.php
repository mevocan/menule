<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;

#[Fillable(['category_id', 'name', 'description', 'price', 'image_path', 'uncertain', 'sort_order', 'ingredients', 'allergens', 'calories', 'info_draft'])]
class Item extends Model
{
    protected $touches = ['category'];

    /**
     * Türk Gıda Kodeksi'nin 14 alerjeni. Sıra ve adlar frontend'deki utils/allergens.ts ile aynı.
     * null: bilgi girilmemiş, []: alerjen yok.
     */
    public const ALLERGENS = [
        'gluten', 'kabuklu', 'yumurta', 'balik', 'yer_fistigi', 'soya', 'sut',
        'sert_kabuklu', 'kereviz', 'hardal', 'susam', 'sulfit', 'aci_bakla', 'yumusakca',
    ];

    /** Kalori üst sınırı (porsiyon başına kcal). */
    public const MAX_CALORIES = 5000;

    protected function casts(): array
    {
        return [
            'uncertain' => 'boolean',
            'allergens' => 'array',
            'calories' => 'integer',
            'info_draft' => 'boolean',
        ];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function deleteImage(): void
    {
        if ($this->image_path) {
            Storage::disk('public')->delete($this->image_path);
        }
    }

    /**
     * Müşteriye gösterilen bilgi. Yapay zekâ taslağı (info_draft) sahip onaylayana kadar gösterilmez.
     *
     * @return array{ingredients: ?string, allergens: ?array, calories: ?int}
     */
    public function publicInfo(): array
    {
        if ($this->info_draft) {
            return ['ingredients' => null, 'allergens' => null, 'calories' => null];
        }

        return ['ingredients' => $this->ingredients, 'allergens' => $this->allergens, 'calories' => $this->calories];
    }

    public function toApi(): array
    {
        return [
            'id' => $this->id,
            'category_id' => $this->category_id,
            'name' => $this->name,
            'description' => $this->description,
            'price' => $this->price === null ? null : (float) $this->price,
            'image_url' => $this->image_path ? Storage::disk('public')->url($this->image_path) : null,
            'uncertain' => $this->uncertain,
            'sort_order' => $this->sort_order,
            'ingredients' => $this->ingredients,
            'allergens' => $this->allergens,
            'calories' => $this->calories,
            'info_draft' => $this->info_draft,
        ];
    }
}
