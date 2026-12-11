# Menüle

Restoranlar için QR menü. Kâğıt menünün fotoğrafını çekin; ürünler ve fiyatlar okunur, emin olunamayanlar sarıyla işaretlenir. Siz kontrol edip yayınlarsınız, müşterileriniz QR kodu okutunca menü telefonlarında açılır.

**Canlı:** https://menule.mevlutcandag.com

![Menüle düzenleme ekranı](frontend/public/screenshots/02-menu-duzenleme.png)

## Nasıl çalışır

### 1. Menünün fotoğrafını çekin

Telefonla çekin ya da galeriden seçin, tek seferde en fazla 5 fotoğraf. Fotoğraf şart değil: menü kategorilerle elle de yazılabilir. Boş panel iki yolu yan yana sunar.

![Boş panel: fotoğraftan oku veya elle ekle](frontend/public/screenshots/01-bos-panel.png)

### 2. Sarı işaretlileri kontrol edin

Okunan ürünler kategorileriyle düzenleme ekranına yazılır. Okunamayan fiyatlar boş bırakılır, emin olunamayan ürünler fosforlu kalemle işaretlenir. Okuma mevcut menüyü silmez, ürünleri sona ekler.

![Düzenleme ekranı, işaretli ürün](frontend/public/screenshots/02-menu-duzenleme.png)

### 3. Tema seçin

Menü bütün temalarda yan yana önizlenir. Seçilen tema hemen kaydedilir.

![Tema seçimi](frontend/public/screenshots/03-temalar.jpg)

### 4. QR kodu basın

Masa kartı: A6 boyutunda, basılmaya hazır kart. Dört şablon (menü temasıyla uyumlu, Gece, Beyaz, Renkli), restoran adı veya logo, "Menümüz için QR kodu okutunuz" ya da "MENÜ" yazısı; 300 dpi PNG olarak indirilir. Sadece QR kodu da indirilebilir: dört stil, ortada isteğe bağlı logo, PNG (2048 piksel) veya SVG. Hepsi tarayıcıda üretilir, sunucuda saklanmaz.

![QR kodu](frontend/public/screenshots/04-qr.png)

## Müşterinin gördüğü menü

`/qr/{slug}` adresi, sunucuda render edilir (SSR), uygulama veya üyelik gerektirmez.

| Vitrin | Ocak | Çini | Pano | Akşam |
|---|---|---|---|---|
| ![Vitrin teması](frontend/public/screenshots/menu-vitrin.jpg) | ![Ocak teması](frontend/public/screenshots/menu-ocak.jpg) | ![Çini teması](frontend/public/screenshots/menu-cini.jpg) | ![Pano teması](frontend/public/screenshots/menu-pano.jpg) | ![Akşam teması](frontend/public/screenshots/menu-aksam.jpg) |

## Özellikler

- **Fotoğraftan okuma:** ürün, açıklama, fiyat ve kategori. Porsiyon farkı ayrı satır olur ("Adana 1.5 Porsiyon"). Adres, telefon, wifi şifresi gibi menü dışı yazılar atlanır. Görsel menü değilse reddedilir.
- **Uydurma yok:** okunamayan fiyat `null`, emin olunmayan ürün `uncertain` olarak işaretlenir.
- **Düzenleme:** kategori ve ürün ekleme, silme, sıralama, ürünü başka kategoriye taşıma, ürün fotoğrafı.
- **Logo:** menünün başında ve isteğe bağlı olarak QR kodun ortasında.
- **Sabit adres:** slug restoran adından üretilir ve yayınlandıktan sonra değişmez, basılı QR kodlar bozulmaz.
- **Limit:** restoran başına takvim ayında 10 fotoğraf okuma. Elle düzenlemenin sınırı yok.
- **Telefonda tam çalışan panel.**

<img src="frontend/public/screenshots/05-panel-telefon.png" alt="Panel telefonda" width="300">

## Teknik yapı

| Klasör | |
|---|---|
| `backend/` | Laravel, yalnızca API. Sanctum (SPA cookie), PostgreSQL, `database` kuyruk sürücüsü, `public` disk. |
| `frontend/` | Nuxt 4, TypeScript, Tailwind 4, Pinia ORM. `/qr/[slug]` SSR. QR: `qr-code-styling`. |
| `docker/` | Yerel geliştirme imajı (PHP 8.4 CLI). |

Menü okuma akışı: tarayıcı fotoğrafı küçültür (uzun kenar 2000px, JPEG) → `POST /api/menu-imports` → `ReadMenuJob` → `MenuReader` (Anthropic Messages API, tüm fotoğraflar tek istekte, structured output) → Laravel Validator → `categories` ve `items` tablolarına yazma. Frontend 2 saniyede bir `GET /api/menu-imports/{id}` ile durumu sorar. Geçersiz yanıt bir kez tekrar denenir.

### Veri modeli

| Tablo | Alanlar |
|---|---|
| `restaurants` | user_id, name, slug (unique), theme, logo_path, published_at |
| `categories` | restaurant_id, name, sort_order |
| `items` | category_id, name, description, price, image_path, uncertain, sort_order |
| `menu_imports` | restaurant_id, image_paths, image_count, status, error |

## Yerel geliştirme

Gerekenler: Docker, Node 22.

```bash
# Backend: PostgreSQL, API (localhost:8000) ve kuyruk worker'ı
cp backend/.env.example backend/.env
# backend/.env içinde:
#   DB_CONNECTION=pgsql  DB_HOST=db  DB_PORT=5432  DB_DATABASE=qr  DB_USERNAME=qr  DB_PASSWORD=qr_local
#   SESSION_DOMAIN=localhost  ANTHROPIC_API_KEY=...
docker compose up -d
docker compose exec app composer install
docker compose exec app php artisan key:generate
docker compose exec app php artisan migrate
docker compose exec app php artisan storage:link

# Frontend (localhost:3000)
cd frontend
npm install
npm run dev
```

Menü okumayı arayüz olmadan denemek için:

```bash
docker compose exec app php artisan menu:read storage/app/ornek1.jpg storage/app/ornek2.jpg
```

## Mobil uygulama

`mobile/` restoran sahibinin paneli, Flutter ile (Android ve iOS). Web ile aynı API'yi kullanır; giriş Sanctum token ile yapılır (`/login` ve `/register` isteğine `device_name` eklenince yanıtta `token` döner). Ekranlar: giriş/kayıt, menü düzenleme ve fotoğraftan okuma (kamera veya galeri), tasarım (yayınla, tema, restoran bilgileri, QR'ı PNG olarak paylaş).

```bash
cd mobile
flutter run                                                  # canlı API'ye bağlanır
flutter run --dart-define=API_URL=http://10.0.2.2:8000       # Android emülatöründen yerel backend
```

`API_URL` ve `SITE_URL` derleme zamanında verilir; varsayılanlar canlı adreslerdir. Yerel backend için düz HTTP yalnızca debug derlemesinde açıktır.

## Deploy (Coolify)

Backend ve frontend aynı repodan iki ayrı Dockerfile uygulaması olarak çalışır.

| Servis | Base directory | Port | Domain |
|---|---|---|---|
| Backend | `/backend` | 80 | `api.menule.mevlutcandag.com` |
| Frontend | `/frontend` | 3000 | `menule.mevlutcandag.com` |
| PostgreSQL | | | Coolify veritabanı |

- Backend imajı tek container: nginx + php-fpm + `queue:work` (supervisord). Açılışta `config:cache`, `route:cache`, `migrate --force`, `storage:link` çalışır.
- `/var/www/html/storage/app` kalıcı volume olarak bağlanmalı (ürün görselleri, logolar, menü fotoğrafları).
- Sanctum cookie için iki servis aynı ana alan adı altında olmalı: `SESSION_DOMAIN=.menule.mevlutcandag.com`, `SANCTUM_STATEFUL_DOMAINS=menule.mevlutcandag.com`, `FRONTEND_URL=https://menule.mevlutcandag.com`.
- Frontend: `NUXT_PUBLIC_API_BASE` ve `NUXT_PUBLIC_SITE_URL` çalışma anında okunur.
