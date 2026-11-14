import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../price.dart';
import '../session.dart';
import '../theme.dart';
import 'item_sheet.dart';
import 'menu_import.dart';

/// The menu as a ruled adisyon sheet: categories, items, prices. Photo reading sits on the same screen.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.session});

  final Session session;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  Api get api => widget.session.api;

  late final _import = ImportController(api, onDone: _reload);
  final _newCategory = TextEditingController();
  final _firstUncertain = GlobalKey();

  List<Category>? _categories;
  String _loadError = '';
  String _categoryError = '';
  bool _addingCategory = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _import.dispose();
    _newCategory.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = '');
    try {
      await Future.wait([_reload(), _import.load()]);
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    }
  }

  Future<void> _reload() async {
    final data = await api.get('/categories') as List;
    if (!mounted) return;
    setState(() => _categories = [for (final c in data) Category.fromJson(c as Map<String, dynamic>)]);
  }

  Future<void> _quiet(Future<void> Function() action) async {
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    try {
      await _reload();
    } on ApiException {
      // The next pull-to-refresh will catch up.
    }
  }

  Future<void> _addCategory() async {
    final name = _newCategory.text.trim();
    if (name.isEmpty) {
      setState(() => _categoryError = 'Kategorinin adını yazın.');
      return;
    }
    setState(() {
      _addingCategory = true;
      _categoryError = '';
    });
    try {
      await api.post('/categories', {'name': name});
      _newCategory.clear();
      await _reload();
    } on ApiException catch (e) {
      setState(() => _categoryError = e.message);
    } finally {
      if (mounted) setState(() => _addingCategory = false);
    }
  }

  Future<void> _openItem(Category category, [Item? item]) async {
    await showItemSheet(context, api: api, categories: _categories!, category: category, item: item);
    await _quiet(() async {});
  }

  Future<void> _categoryAction(Category category, String action) async {
    final list = _categories!;
    switch (action) {
      case 'rename':
        final name = await _askName(category.name);
        if (name != null && name != category.name) {
          await _quiet(() => api.put('/categories/${category.id}', {'name': name}));
        }
      case 'up' || 'down':
        final ids = [for (final c in list) c.id];
        final from = ids.indexOf(category.id);
        final to = from + (action == 'up' ? -1 : 1);
        if (to < 0 || to >= ids.length) return;
        ids.insert(to, ids.removeAt(from));
        await _quiet(() => api.put('/categories/order', {'ids': ids}));
      case 'delete':
        final count = category.items.length;
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Kategori silinsin mi?', style: T.h2),
            content: Text(
              count == 0
                  ? '“${category.name}” menünüzden kaldırılır.'
                  : '“${category.name}” ve içindeki $count ürün menünüzden kaldırılır.',
              style: T.body,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: C.redpen),
                child: const Text('Sil'),
              ),
            ],
          ),
        );
        if (ok == true) await _quiet(() => api.delete('/categories/${category.id}'));
    }
  }

  Future<String?> _askName(String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kategori adı', style: T.h2),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          style: T.body,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Kaydet')),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories;

    if (categories == null) {
      return Center(
        child: _loadError.isEmpty
            ? const CircularProgressIndicator(color: C.ink)
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Notice(_loadError),
                    const SizedBox(height: 16),
                    OutlinedButton(onPressed: _load, child: const Text('Tekrar dene')),
                  ],
                ),
              ),
      );
    }

    final hasItems = categories.any((c) => c.items.isNotEmpty);
    final uncertain = [for (final c in categories) ...c.items.where((i) => i.uncertain)];
    final restaurant = widget.session.restaurant!;

    return RefreshIndicator(
      color: C.ink,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
        children: [
          Text(restaurant.name, style: T.h1),
          const SizedBox(height: 4),
          Text(
            restaurant.published ? 'Yayında' : 'Yayında değil. Tasarım sekmesinden yayınlayın.',
            style: archivo(15, color: restaurant.published ? C.ink : C.graphite2, weight: restaurant.published ? 600 : 400),
          ),
          const SizedBox(height: 24),
          if (!hasItems) ...[
            Text('Menünüz henüz boş', style: T.h2),
            const SizedBox(height: 8),
            Text('Kâğıt menünüzün fotoğrafını okutun ya da ürünleri kendiniz yazın. İkisini birlikte de kullanabilirsiniz.',
                style: archivo(16, color: C.graphite2, height: 1.5)),
            const SizedBox(height: 20),
          ],
          ImportPanel(controller: _import, prominent: !hasItems),
          if (uncertain.isNotEmpty) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  final target = _firstUncertain.currentContext;
                  if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300), alignment: 0.2);
                },
                child: Text('${uncertain.length} ürünü kontrol edin'),
              ),
            ),
          ],
          for (final (ci, category) in categories.indexed) ...[
            const SizedBox(height: 32),
            _CategoryHeader(
              category: category,
              first: ci == 0,
              last: ci == categories.length - 1,
              onAction: (a) => _categoryAction(category, a),
            ),
            const SizedBox(height: 12),
            const Divider(),
            for (final item in category.items) ...[
              _ItemRow(
                key: uncertain.isNotEmpty && item.id == uncertain.first.id ? _firstUncertain : null,
                item: item,
                onTap: () => _openItem(category, item),
              ),
              const Divider(),
            ],
            InkWell(
              onTap: () => _openItem(category),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    const Icon(Icons.add, color: C.ink, size: 20),
                    const SizedBox(width: 8),
                    Text('Ürün ekle', style: archivo(16, weight: 600, color: C.ink)),
                  ],
                ),
              ),
            ),
            const Divider(),
          ],
          const SizedBox(height: 40),
          Text(categories.isEmpty ? 'Elle ekle' : 'Yeni kategori', style: archivo(18, weight: 650)),
          const SizedBox(height: 4),
          Text(
            categories.isEmpty
                ? 'Önce bir kategori ekleyin, sonra ürünlerini ve fiyatlarını yazın.'
                : 'Yeni kategori menünün sonuna eklenir.',
            style: T.small,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _newCategory,
            textCapitalization: TextCapitalization.sentences,
            style: T.body,
            onSubmitted: (_) => _addCategory(),
            decoration: InputDecoration(
              hintText: 'Örnek: Çorbalar, Kebaplar, İçecekler',
              errorText: _categoryError.isEmpty ? null : _categoryError,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _addingCategory ? null : _addCategory,
              child: Text(_addingCategory ? 'Ekleniyor…' : 'Kategori ekle'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category, required this.first, required this.last, required this.onAction});

  final Category category;
  final bool first;
  final bool last;
  final void Function(String) onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(category.name, style: T.h2)),
        PopupMenuButton<String>(
          tooltip: '${category.name} kategorisi',
          icon: const Icon(Icons.more_horiz, color: C.graphite2),
          color: C.paper,
          onSelected: onAction,
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'rename', child: Text('Adını değiştir')),
            if (!first) const PopupMenuItem(value: 'up', child: Text('Yukarı taşı')),
            if (!last) const PopupMenuItem(value: 'down', child: Text('Aşağı taşı')),
            PopupMenuItem(value: 'delete', child: Text('Kategoriyi sil', style: archivo(16, color: C.redpen))),
          ],
        ),
      ],
    );
  }
}

/// One adisyon row: the name (highlighted when uncertain) and a ruled price column.
class _ItemRow extends StatelessWidget {
  const _ItemRow({super.key, required this.item, required this.onTap});

  final Item item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final price = item.price;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: item.uncertain
            ? const BoxDecoration(border: Border(left: BorderSide(color: C.markerEdge, width: 3)))
            : null,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(item.uncertain ? 9 : 12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            item.name,
                            style: T.item.copyWith(backgroundColor: item.uncertain ? C.marker : null),
                          ),
                          if (item.uncertain)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(color: C.marker, borderRadius: BorderRadius.circular(2)),
                              child: Text('Kontrol et', style: archivo(14, weight: 600)),
                            ),
                        ],
                      ),
                      if (item.description != null) ...[
                        const SizedBox(height: 2),
                        Text(item.description!, style: T.small),
                      ],
                    ],
                  ),
                ),
              ),
              if (item.imageUrl != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(item.imageUrl!, width: 44, height: 44, fit: BoxFit.cover, cacheWidth: 132),
                  ),
                ),
              Container(
                width: 96,
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                decoration: const BoxDecoration(border: Border(left: BorderSide(color: C.rule))),
                alignment: Alignment.topRight,
                child: price != null
                    ? Text(formatPrice(price), style: T.item.copyWith(fontFeatures: const [FontFeature.tabularFigures()]))
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        color: item.uncertain ? C.marker : null,
                        child: Text(item.uncertain ? 'Fiyat yok' : '—', style: T.small),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
