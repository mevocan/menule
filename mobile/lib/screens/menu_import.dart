import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';

const maxPhotos = 5;
const _pollEvery = Duration(seconds: 2);
const _failedFallback = 'Menü okunamadı. Fotoğraflar hakkınızdan düşülmedi. Tekrar deneyin.';

/// Reading a menu from photos: the monthly quota, the photos picked for the next read,
/// and the read in progress (polled every 2s until done or failed). Same rules as the web panel.
class ImportController extends ChangeNotifier {
  ImportController(this.api, {required this.onDone});

  final Api api;

  /// Reloads the menu after a read; returns nothing, the screen shows the new rows.
  final Future<void> Function() onDone;

  final _picker = ImagePicker();

  Quota? quota;
  MenuImport? current;
  final photos = <XFile>[];
  bool sending = false;
  String error = '';
  String result = '';
  Timer? _timer;
  bool _disposed = false;

  bool get reading => current?.pending ?? false;
  bool get busy => reading || sending;

  /// Why the picked photos can't be read as they are; empty when they can.
  String get selectionProblem {
    final n = photos.length;
    final left = quota?.remaining;
    if (left == 0) return limitMessage;
    if (n > maxPhotos) return 'Tek seferde en fazla $maxPhotos fotoğraf yükleyebilirsiniz. ${n - maxPhotos} fotoğrafı kaldırın.';
    if (left != null && n > left) return 'Bu ay $left fotoğraf hakkınız kaldı. En fazla $left fotoğraf seçin.';
    return '';
  }

  String get limitMessage =>
      'Bu ayki ${quota?.limit ?? 10} fotoğraf hakkınız doldu. Ürünleri elle ekleyebilirsiniz; hakkınız ayın 1\'inde yenilenir.';

  Future<void> load() async {
    final data = await api.get('/menu-imports') as Map<String, dynamic>;
    quota = Quota.fromJson(data);
    final latest = data['latest'];
    if (latest is Map<String, dynamic>) {
      final read = MenuImport.fromJson(latest);
      if (read.pending) {
        current = read;
        _schedule();
      }
    }
    _notify();
  }

  /// Uzun kenar 2000px, JPEG: the picker resizes, as the browser does on the web.
  Future<void> pickCamera() async {
    final photo = await _picker.pickImage(source: ImageSource.camera, maxWidth: 2000, maxHeight: 2000, imageQuality: 85);
    if (photo != null) _add([photo]);
  }

  Future<void> pickGallery() async {
    final left = maxPhotos - photos.length;
    final picked = await _picker.pickMultiImage(
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
      limit: left >= 2 ? left : null,
    );
    _add(picked);
  }

  void _add(List<XFile> files) {
    if (files.isEmpty) return;
    error = '';
    result = '';
    photos.addAll(files);
    _notify();
  }

  void remove(XFile photo) {
    photos.remove(photo);
    error = '';
    _notify();
  }

  Future<void> submit() async {
    if (busy || photos.isEmpty || selectionProblem.isNotEmpty) return;
    error = '';
    result = '';
    sending = true;
    _notify();
    try {
      final data = await api.upload('/menu-imports', 'images[]', [for (final p in photos) p.path]) as Map<String, dynamic>;
      quota = Quota.fromJson(data);
      current = MenuImport.fromJson(data['import'] as Map<String, dynamic>);
      _schedule();
    } on ApiException catch (e) {
      error = e.message;
      if (e.status == 422) _refreshQuota();
    } finally {
      sending = false;
      _notify();
    }
  }

  void _refreshQuota() {
    api.get('/menu-imports').then((d) {
      quota = Quota.fromJson(d as Map<String, dynamic>);
      _notify();
    }).catchError((_) {});
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(_pollEvery, _tick);
  }

  Future<void> _tick() async {
    final id = current?.id;
    if (id == null || _disposed) return;
    MenuImport next;
    try {
      next = MenuImport.fromJson(await api.get('/menu-imports/$id') as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.unauthorized) return;
      if (e.status == 404) {
        current = null;
        error = _failedFallback;
        _notify();
        return;
      }
      // A dropped connection: keep asking.
      _schedule();
      return;
    }
    if (_disposed) return;
    current = next;
    if (next.pending) return _schedule();

    if (next.status == 'done') {
      try {
        await onDone();
      } on ApiException {
        error = 'Ürünler eklendi ama menü yenilenemedi. Aşağı çekip yenileyin.';
      }
      result = _summary(next.addedItems ?? 0, next.skippedItems ?? 0);
      photos.clear();
    } else {
      error = next.error ?? _failedFallback;
      _refreshQuota();
    }
    current = null;
    _notify();
  }

  static String _summary(int added, int skipped) {
    if (added == 0 && skipped > 0) return 'Okunan $skipped ürünün hepsi zaten menünüzde vardı, yeni ürün eklenmedi.';
    if (skipped > 0) return '$added ürün eklendi. $skipped tanesi zaten menünüzde olduğu için eklenmedi.';
    return '$added ürün eklendi.';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// The photo upload area. [prominent] on an empty menu, compact once the menu has items.
class ImportPanel extends StatelessWidget {
  const ImportPanel({super.key, required this.controller, required this.prominent});

  final ImportController controller;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final quota = c.quota;
        final problem = c.selectionProblem;
        final full = quota?.remaining == 0;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: prominent ? C.carbon : C.paper,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: prominent ? C.lineStrong : C.rule),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(prominent ? 'Fotoğraftan oku' : 'Fotoğraftan ekle', style: archivo(18, weight: 650)),
              const SizedBox(height: 4),
              Text(
                prominent
                    ? 'Ürünler ve fiyatlar fotoğraftan okunup buraya yazılır. Emin olunamayanlar sarıyla işaretlenir, siz kontrol edip düzeltirsiniz.'
                    : 'Menünüzün başka bir sayfası mı var? Okunan ürünler menünün sonuna eklenir, mevcut ürünler silinmez.',
                style: T.small,
              ),
              const SizedBox(height: 16),
              if (c.reading)
                const _Reading()
              else ...[
                if (c.photos.isNotEmpty) ...[
                  _Thumbs(controller: c),
                  const SizedBox(height: 12),
                ],
                if (problem.isNotEmpty) ...[Notice(problem), const SizedBox(height: 12)],
                if (c.error.isNotEmpty) ...[Notice(c.error), const SizedBox(height: 12)],
                if (c.result.isNotEmpty) ...[Notice(c.result, error: false), const SizedBox(height: 12)],
                if (c.photos.isNotEmpty)
                  FilledButton(
                    onPressed: c.sending || problem.isNotEmpty ? null : c.submit,
                    child: Text(c.sending
                        ? 'Gönderiliyor…'
                        : '${c.photos.length} fotoğrafı oku'),
                  ),
                if (c.photos.isNotEmpty) const SizedBox(height: 8),
                if (!full && c.photos.length < maxPhotos)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: c.sending ? null : c.pickCamera,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Çek'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: c.sending ? null : c.pickGallery,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Galeri'),
                        ),
                      ),
                    ],
                  ),
              ],
              if (quota != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Bu ay kalan: ${quota.remaining}/${quota.limit}',
                  style: T.small,
                  textAlign: prominent ? TextAlign.end : TextAlign.start,
                ),
              ],
              if (prominent && !c.reading && c.photos.isEmpty) ...[
                const SizedBox(height: 4),
                Text('En fazla $maxPhotos fotoğraf. Menünün tamamı görünsün, yazılar net olsun.', style: T.small),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Thumbs extends StatelessWidget {
  const _Thumbs({required this.controller});

  final ImportController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final photo = controller.photos[i];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(File(photo.path), width: 72, height: 88, fit: BoxFit.cover, cacheWidth: 216),
              ),
              Positioned(
                top: -6,
                right: -6,
                child: Material(
                  color: C.graphite,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: controller.sending ? null : () => controller.remove(photo),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: C.paper, semanticLabel: '${i + 1}. fotoğrafı kaldır'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: C.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Menünüz okunuyor. Bu ekrandan çıkabilirsiniz; bitince ürünler menünüze eklenir.',
            style: archivo(15, height: 1.4),
          ),
        ),
      ],
    );
  }
}
