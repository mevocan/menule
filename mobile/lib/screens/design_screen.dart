import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../models.dart';
import '../qr.dart';
import '../session.dart';
import '../theme.dart';

/// The public address encoded in QR codes, set at build time like API_URL.
const siteUrl = String.fromEnvironment('SITE_URL', defaultValue: 'https://menule.mevlutcandag.com');

/// Publish, theme, restaurant details and the QR code.
class DesignScreen extends StatefulWidget {
  const DesignScreen({super.key, required this.session});

  final Session session;

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  Session get session => widget.session;
  Api get api => session.api;
  Restaurant get restaurant => session.restaurant!;
  String get menuUrl => '$siteUrl/qr/${restaurant.slug}';

  late final _name = TextEditingController(text: restaurant.name);

  /// Which part is busy: publish, theme:KEY, name, logo, share.
  String? _pending;
  String _publishError = '';
  String _detailsError = '';
  QrStyle _style = qrStyles.first;
  bool _withLogo = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<bool> _run(String what, Future<void> Function() action, void Function(String) onError) async {
    setState(() => _pending = what);
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      if (mounted) setState(() => onError(e.message));
      return false;
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _publish() => _run('publish', () async {
        _publishError = '';
        session.setRestaurant(await api.post('/restaurant/publish') as Map<String, dynamic>);
        if (mounted) toast(context, 'Menünüz yayında.');
      }, (m) => _publishError = m);

  Future<void> _chooseTheme(PublicTheme theme) async {
    if (_pending != null || theme.key == restaurant.theme) return;
    final ok = await _run('theme:${theme.key}', () async {
      session.setRestaurant(await api.put('/restaurant', {'theme': theme.key}) as Map<String, dynamic>);
    }, (m) => toast(context, m));
    if (ok && mounted) toast(context, '${theme.name} teması seçildi');
  }

  Future<void> _saveName() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _detailsError = 'Restoranınızın adını yazın.');
      return;
    }
    _detailsError = '';
    final ok = await _run('name', () async {
      session.setRestaurant(await api.put('/restaurant', {'name': name}) as Map<String, dynamic>);
    }, (m) => _detailsError = m);
    if (ok && mounted) toast(context, 'Kaydedildi');
  }

  Future<void> _pickLogo() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800, imageQuality: 90);
    if (photo == null) return;
    _detailsError = '';
    await _run('logo', () async {
      session.setRestaurant(await api.upload('/restaurant/logo', 'logo', [photo.path]) as Map<String, dynamic>);
    }, (m) => _detailsError = m);
  }

  Future<void> _removeLogo() => _run('logo', () async {
        session.setRestaurant(await api.delete('/restaurant/logo') as Map<String, dynamic>);
      }, (m) => _detailsError = m);

  Future<void> _shareQr() async {
    setState(() => _pending = 'share');
    try {
      final path = await renderQrPng(
        data: menuUrl,
        style: _style,
        logoUrl: _withLogo ? restaurant.logoUrl : null,
        fileName: 'menu-qr-${restaurant.slug}-${_style.key}.png',
      );
      await SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'image/png')], text: menuUrl));
    } catch (_) {
      if (mounted) toast(context, 'QR kodu hazırlanamadı. Tekrar deneyin.');
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _openMenu() async {
    if (!await launchUrl(Uri.parse(menuUrl), mode: LaunchMode.externalApplication) && mounted) {
      toast(context, 'Menü açılamadı.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        if (session.restaurant == null) return const SizedBox.shrink();
        final r = restaurant;
        final hasLogo = r.logoUrl != null;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
          children: [
            // Publish
            Text('Yayın', style: T.h2),
            const SizedBox(height: 8),
            if (r.published) ...[
              Text('Menünüz yayında.', style: archivo(16, weight: 600, color: C.ink)),
              const SizedBox(height: 12),
              Text('Menü adresiniz', style: T.label),
              const SizedBox(height: 4),
              SelectableText(menuUrl, style: T.body),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(onPressed: _openMenu, child: const Text('Aç')),
                  TextButton(
                    onPressed: () => SharePlus.instance.share(ShareParams(text: menuUrl)),
                    child: const Text('Bağlantıyı paylaş'),
                  ),
                ],
              ),
              Text('Bu adres artık değişmez. Menüde ve tasarımda yaptığınız değişiklikler hemen bu adreste görünür.',
                  style: T.small),
            ] else ...[
              Text(
                'Yayınlayınca menünüz $menuUrl adresinde açılır. Yayınladıktan sonra adres değişmez.',
                style: archivo(16, color: C.graphite2, height: 1.5),
              ),
              const SizedBox(height: 12),
              if (_publishError.isNotEmpty) ...[Notice(_publishError), const SizedBox(height: 12)],
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: _pending != null ? null : _publish,
                  child: Text(_pending == 'publish' ? 'Yayınlanıyor…' : 'Yayınla'),
                ),
              ),
            ],
            const _Section(),

            // Theme
            Text('Tema', style: T.h2),
            const SizedBox(height: 4),
            Text('Müşterileriniz menünüzü telefonda böyle görür. Seçtiğiniz tema hemen kaydedilir.', style: T.small),
            const SizedBox(height: 12),
            for (final theme in menuThemes)
              _ThemeOption(
                theme: theme,
                selected: theme.key == r.theme,
                saving: _pending == 'theme:${theme.key}',
                onTap: () => _chooseTheme(theme),
              ),
            if (r.published)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: _openMenu, child: const Text('Menüyü telefonda aç')),
              ),
            const _Section(),

            // QR
            Text('QR kodu', style: T.h2),
            const SizedBox(height: 4),
            Text('Masalara, menüye ya da vitrine basın. Telefonla okutulunca menünüz açılır.', style: T.small),
            if (!r.published) ...[
              const SizedBox(height: 12),
              const Notice('Menünüz henüz yayında değil. Yayınlamadan basarsanız QR kodu okutanlar menüyü göremez.',
                  error: false),
            ],
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 240,
                decoration: BoxDecoration(border: Border.all(color: C.rule), borderRadius: BorderRadius.circular(4)),
                clipBehavior: Clip.antiAlias,
                child: QrPreview(data: menuUrl, style: _style, logoUrl: hasLogo && _withLogo ? r.logoUrl : null),
              ),
            ),
            const SizedBox(height: 16),
            Text('Stil', style: T.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in qrStyles)
                  ChoiceChip(
                    label: Text(s.name),
                    selected: s == _style,
                    onSelected: (_) => setState(() => _style = s),
                    avatar: CircleAvatar(backgroundColor: s.background, child: Icon(Icons.qr_code_2, size: 16, color: s.dots)),
                    showCheckmark: false,
                    selectedColor: C.inkWash,
                    side: BorderSide(color: s == _style ? C.ink : C.rule),
                    labelStyle: archivo(15, weight: s == _style ? 650 : 450),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(_style.description, style: T.small),
            if (hasLogo)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Ortada logo', style: T.body),
                value: _withLogo,
                activeTrackColor: C.ink,
                onChanged: (v) => setState(() => _withLogo = v),
              )
            else ...[
              const SizedBox(height: 8),
              Text('Ortaya logo koymak için aşağıdan logo yükleyin.', style: T.small),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _pending != null ? null : _shareQr,
              icon: const Icon(Icons.ios_share),
              label: Text(_pending == 'share' ? 'Hazırlanıyor…' : 'PNG olarak paylaş'),
            ),
            const SizedBox(height: 8),
            Text(
              'En az 3 cm genişlikte basın. Bastırmadan önce telefonunuzun kamerasıyla okutup menünün açıldığını deneyin. '
              'Matbaa için SVG gerekirse web panelinden indirebilirsiniz.',
              style: T.small,
            ),
            const _Section(),

            // Details
            Text('Restoran bilgileri', style: T.h2),
            const SizedBox(height: 12),
            if (_detailsError.isNotEmpty) ...[Notice(_detailsError), const SizedBox(height: 12)],
            Text('Restoran adı', style: T.label),
            const SizedBox(height: 6),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              style: T.body,
              decoration: InputDecoration(
                helperText: r.published
                    ? 'Menünüz yayında olduğu için adresi değişmez. Yeni ad yalnızca menünün başlığında görünür.'
                    : 'Menü adresiniz addan oluşturulur: $menuUrl',
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: _pending != null ? null : _saveName,
                child: Text(_pending == 'name' ? 'Kaydediliyor…' : 'Adı kaydet'),
              ),
            ),
            const SizedBox(height: 24),
            Text.rich(TextSpan(children: [
              TextSpan(text: 'Logo', style: T.label),
              TextSpan(text: ' (isteğe bağlı)', style: archivo(14, color: C.graphite2)),
            ])),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(border: Border.all(color: C.rule), borderRadius: BorderRadius.circular(4)),
                  clipBehavior: Clip.antiAlias,
                  child: hasLogo
                      ? Image.network(r.logoUrl!, fit: BoxFit.contain)
                      : const Icon(Icons.storefront_outlined, color: C.graphite2),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _pending != null ? null : _pickLogo,
                  child: Text(_pending == 'logo' ? 'Yükleniyor…' : (hasLogo ? 'Değiştir' : 'Logo yükle')),
                ),
                if (hasLogo)
                  TextButton(
                    onPressed: _pending != null ? null : _removeLogo,
                    style: TextButton.styleFrom(foregroundColor: C.redpen),
                    child: const Text('Kaldır'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text('JPG, PNG veya WEBP, en fazla 2 MB. Menünün başında görünür.', style: T.small),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section();

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Divider());
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.theme, required this.selected, required this.saving, required this.onTap});

  final PublicTheme theme;
  final bool selected;
  final bool saving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? C.inkWash : C.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: selected ? C.ink : C.rule, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Color(theme.ground),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: C.rule),
                  ),
                  alignment: Alignment.center,
                  child: Text('Aa', style: heading(18, color: Color(theme.ink))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(theme.name, style: archivo(17, weight: 650))),
                          if (saving)
                            Text('Kaydediliyor…', style: T.small)
                          else if (selected)
                            Text('Seçili', style: archivo(14, weight: 650, color: C.ink)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(theme.description, style: T.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
