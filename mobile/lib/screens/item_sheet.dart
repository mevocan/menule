import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../models.dart';
import '../price.dart';
import '../theme.dart';

/// Adds an item to [category] (item == null) or edits one. The caller reloads the menu afterwards:
/// image changes save at once, even when the sheet is then swiped away.
Future<void> showItemSheet(
  BuildContext context, {
  required Api api,
  required List<Category> categories,
  required Category category,
  Item? item,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ItemSheet(api: api, categories: categories, category: category, item: item),
  );
}

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.api, required this.categories, required this.category, this.item});

  final Api api;
  final List<Category> categories;
  final Category category;
  final Item? item;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _description = TextEditingController(text: widget.item?.description);
  late final _price = TextEditingController(text: widget.item?.price == null ? '' : formatAmount(widget.item!.price!));
  late int _categoryId = widget.category.id;
  late String? _imageUrl = widget.item?.imageUrl;

  bool _pending = false;
  String _error = '';
  Map<String, String> _fields = {};

  Item? get item => widget.item;
  bool get creating => item == null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, {bool close = false}) async {
    setState(() {
      _pending = true;
      _error = '';
      _fields = {};
    });
    try {
      await action();
      if (close && mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _fields = e.fields;
          _error = e.fields.isEmpty || !e.fields.keys.any(['name', 'description', 'price'].contains) ? e.message : '';
        });
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    double? price;
    try {
      price = parsePrice(_price.text);
    } on FormatException {
      setState(() => _fields = {'price': priceError});
      return;
    }
    if (name.isEmpty) {
      setState(() => _fields = {'name': 'Ürünün adını yazın.'});
      return;
    }
    final description = _description.text.trim();
    final body = <String, dynamic>{
      'name': name,
      'description': description.isEmpty ? null : description,
      'price': price,
    };

    await _run(close: true, () async {
      if (creating) {
        await widget.api.post('/categories/${widget.category.id}/items', body);
      } else {
        // Saving an item the owner has looked at clears the highlighter, as on the web.
        if (item!.uncertain) body['uncertain'] = false;
        if (_categoryId != item!.categoryId) body['category_id'] = _categoryId;
        await widget.api.put('/items/${item!.id}', body);
      }
    });
  }

  Future<void> _confirm() => _run(close: true, () => widget.api.put('/items/${item!.id}', {'uncertain': false}));

  Future<void> _move(int by) async {
    final ids = [for (final i in widget.category.items) i.id];
    final from = ids.indexOf(item!.id);
    final to = from + by;
    if (to < 0 || to >= ids.length) return;
    ids.insert(to, ids.removeAt(from));
    await _run(close: true, () => widget.api.put('/categories/${widget.category.id}/items/order', {'ids': ids}));
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ürün silinsin mi?', style: T.h2),
        content: Text('“${item!.name}” menünüzden kaldırılır.', style: T.body),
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
    if (ok == true) await _run(close: true, () => widget.api.delete('/items/${item!.id}'));
  }

  Future<void> _pickImage() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
    if (photo == null) return;
    await _run(() async {
      final data = await widget.api.upload('/items/${item!.id}/image', 'image', [photo.path]) as Map<String, dynamic>;
      setState(() => _imageUrl = data['image_url'] as String?);
    });
  }

  Future<void> _removeImage() => _run(() async {
        await widget.api.delete('/items/${item!.id}/image');
        setState(() => _imageUrl = null);
      });

  @override
  Widget build(BuildContext context) {
    final index = item == null ? -1 : widget.category.items.indexWhere((i) => i.id == item!.id);

    return PopScope(
      canPop: !_pending,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(creating ? 'Ürün ekle' : 'Ürünü düzenle', style: T.h2),
            Text(widget.category.name, style: T.small),
            const SizedBox(height: 16),
            if (item?.uncertain ?? false) ...[
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF6C7),
                  border: Border(left: BorderSide(color: C.markerEdge, width: 3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Bu ürün emin olunamadan okundu. Fotoğrafla karşılaştırın.', style: archivo(15, height: 1.4)),
                    ),
                    TextButton(onPressed: _pending ? null : _confirm, child: const Text('Doğru')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_error.isNotEmpty) ...[Notice(_error), const SizedBox(height: 16)],
            _label('Ürün adı'),
            TextField(
              controller: _name,
              autofocus: creating,
              textCapitalization: TextCapitalization.sentences,
              style: T.body,
              decoration: InputDecoration(errorText: _fields['name']),
            ),
            const SizedBox(height: 16),
            _label('Açıklama', optional: true),
            TextField(
              controller: _description,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              style: T.body,
              decoration: InputDecoration(errorText: _fields['description']),
            ),
            const SizedBox(height: 16),
            _label('Fiyat', optional: true),
            TextField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: T.body,
              decoration: InputDecoration(
                suffixText: '₺',
                hintText: 'Örnek: 120 veya 87,50',
                errorText: _fields['price'],
              ),
            ),
            if (!creating && widget.categories.length > 1) ...[
              const SizedBox(height: 16),
              _label('Kategori'),
              DropdownButtonFormField<int>(
                initialValue: _categoryId,
                style: T.body,
                items: [
                  for (final c in widget.categories) DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: _pending ? null : (v) => setState(() => _categoryId = v ?? _categoryId),
                decoration: const InputDecoration(helperText: 'Başka kategoriye taşınan ürün oranın sonuna eklenir.'),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _pending ? null : _save, child: Text(_pending ? 'Kaydediliyor…' : 'Kaydet')),
            if (!creating) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              _label('Ürün fotoğrafı', optional: true),
              Row(
                children: [
                  if (_imageUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(_imageUrl!, width: 72, height: 72, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                  ],
                  TextButton(
                    onPressed: _pending ? null : _pickImage,
                    child: Text(_imageUrl == null ? 'Fotoğraf ekle' : 'Değiştir'),
                  ),
                  if (_imageUrl != null)
                    TextButton(
                      onPressed: _pending ? null : _removeImage,
                      style: TextButton.styleFrom(foregroundColor: C.redpen),
                      child: const Text('Kaldır'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _pending || index <= 0 ? null : () => _move(-1),
                    icon: const Icon(Icons.arrow_upward),
                    label: const Text('Yukarı taşı'),
                  ),
                  TextButton.icon(
                    onPressed: _pending || index < 0 || index >= widget.category.items.length - 1 ? null : () => _move(1),
                    icon: const Icon(Icons.arrow_downward),
                    label: const Text('Aşağı taşı'),
                  ),
                  TextButton.icon(
                    onPressed: _pending ? null : _delete,
                    style: TextButton.styleFrom(foregroundColor: C.redpen),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Ürünü sil'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text, {bool optional = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: text, style: T.label),
          if (optional) TextSpan(text: ' (isteğe bağlı)', style: archivo(14, color: C.graphite2)),
        ])),
      );
}
