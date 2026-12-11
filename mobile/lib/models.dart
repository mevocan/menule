/// API shapes. Field names follow the backend's `toApi()`.
library;

double? _price(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));

class Restaurant {
  Restaurant({
    required this.id,
    required this.name,
    required this.slug,
    required this.theme,
    required this.logoUrl,
    required this.publishedAt,
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) => Restaurant(
        id: j['id'] as int,
        name: j['name'] as String,
        slug: j['slug'] as String,
        theme: (j['theme'] as String?) ?? 'klasik',
        logoUrl: j['logo_url'] as String?,
        publishedAt: j['published_at'] as String?,
      );

  final int id;
  final String name;
  final String slug;
  final String theme;
  final String? logoUrl;
  final String? publishedAt;

  bool get published => publishedAt != null;
}

class Item {
  Item({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.uncertain,
  });

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as int,
        categoryId: j['category_id'] as int,
        name: j['name'] as String,
        description: j['description'] as String?,
        price: _price(j['price']),
        imageUrl: j['image_url'] as String?,
        uncertain: j['uncertain'] == true,
      );

  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final double? price;
  final String? imageUrl;
  final bool uncertain;
}

class Category {
  Category({required this.id, required this.name, required this.items});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as int,
        name: j['name'] as String,
        items: [for (final i in j['items'] as List) Item.fromJson(i as Map<String, dynamic>)],
      );

  final int id;
  String name;
  final List<Item> items;
}

class Quota {
  Quota({required this.limit, required this.used, required this.remaining});

  factory Quota.fromJson(Map<String, dynamic> j) =>
      Quota(limit: j['limit'] as int, used: j['used'] as int, remaining: j['remaining'] as int);

  final int limit;
  final int used;
  final int remaining;
}

class MenuImport {
  MenuImport({
    required this.id,
    required this.status,
    required this.error,
    required this.addedItems,
    required this.skippedItems,
  });

  factory MenuImport.fromJson(Map<String, dynamic> j) => MenuImport(
        id: j['id'] as int,
        status: j['status'] as String,
        error: j['error'] as String?,
        addedItems: j['added_items'] as int?,
        skippedItems: j['skipped_items'] as int?,
      );

  final int id;

  /// pending, done or failed.
  final String status;
  final String? error;
  final int? addedItems;
  final int? skippedItems;

  bool get pending => status == 'pending';
}

/// The three public menu themes. The key is the stored value; the name is what the owner sees.
class PublicTheme {
  const PublicTheme(this.key, this.name, this.description, this.ground, this.ink);

  final String key;
  final String name;
  final String description;
  final int ground;
  final int ink;
}

const menuThemes = [
  PublicTheme('klasik', 'Çini', 'Beyaz zemin, kobalt mavisi yazı ve çini deseni. Fiyatlar noktalı çizgiyle ürüne bağlanır.',
      0xFFF8FAFD, 0xFF1A2A52),
  PublicTheme('modern', 'Pano', 'Fıstık yeşili zemin, iri ve dar harfler. Menü, kategorilerin büyük bir listesiyle açılır.',
      0xFFCFE6A1, 0xFF13311C),
  PublicTheme('sade', 'Akşam', 'Koyu zemin, ortalanmış sakin yazı. Ürün fotoğrafları tabak gibi yuvarlak görünür.', 0xFF0F2B31,
      0xFFEEF2EC),
  PublicTheme('vitrin', 'Vitrin',
      'Açık zemin, beyaz kartlar. Her ürünün fotoğrafı yanında büyük durur; menü kapak fotoğrafıyla açılır.', 0xFFF6F4F0, 0xFF1E1B18),
  PublicTheme('ocak', 'Ocak',
      'Kömür rengi zemin, ateş turuncusu fiyatlar. Fotoğraflı ürünler tam genişlikte, adı ve fiyatı fotoğrafın üstünde.', 0xFF15110E,
      0xFFF4EDE4),
];
