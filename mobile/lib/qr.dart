import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The four print styles of the web panel (frontend/app/utils/qrStyles.ts), within what qr_flutter can draw:
/// square or round modules and finder patterns. Always dark on light, at least 8:1.
class QrStyle {
  const QrStyle(this.key, this.name, this.description, this.dots, this.corners, this.background, this.round, this.roundEyes);

  final String key;
  final String name;
  final String description;
  final Color dots;
  final Color corners;
  final Color background;
  final bool round;
  final bool roundEyes;

  QrEyeStyle get eyeStyle => QrEyeStyle(eyeShape: roundEyes ? QrEyeShape.circle : QrEyeShape.square, color: corners);

  QrDataModuleStyle get moduleStyle =>
      QrDataModuleStyle(dataModuleShape: round ? QrDataModuleShape.circle : QrDataModuleShape.square, color: dots);
}

const qrStyles = [
  QrStyle('siyah', 'Siyah', 'Kare noktalar, beyaz zemin. Her yazıcıda net çıkar.', Color(0xFF000000), Color(0xFF000000),
      Color(0xFFFFFFFF), false, false),
  QrStyle('cini', 'Çini', 'Lacivert yuvarlak noktalar, kobalt köşeler.', Color(0xFF1A2A52), Color(0xFF2343A0),
      Color(0xFFFFFFFF), true, true),
  QrStyle('pano', 'Pano', 'Fıstık yeşili zemin, koyu yeşil kare noktalar.', Color(0xFF13311C), Color(0xFF13311C),
      Color(0xFFCFE6A1), false, false),
  QrStyle('aksam', 'Akşam', 'Açık zemin üstünde koyu petrol rengi yuvarlak noktalar.', Color(0xFF0F2B31),
      Color(0xFF0F2B31), Color(0xFFEEF2EC), true, true),
];

/// The logo's share of the code's width. With a logo the error correction is H (30% recoverable).
const _logoShare = 0.22;

/// A quiet zone of about four modules for the URL lengths we encode.
const _marginShare = 0.11;

class QrPreview extends StatelessWidget {
  const QrPreview({super.key, required this.data, required this.style, this.logoUrl});

  final String data;
  final QrStyle style;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final size = box.maxWidth;
      final inner = size * (1 - 2 * _marginShare);
      return Container(
        width: size,
        height: size,
        color: style.background,
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            QrImageView(
              data: data,
              size: inner,
              padding: EdgeInsets.zero,
              backgroundColor: style.background,
              errorCorrectionLevel: logoUrl != null ? QrErrorCorrectLevel.H : QrErrorCorrectLevel.Q,
              eyeStyle: style.eyeStyle,
              dataModuleStyle: style.moduleStyle,
            ),
            if (logoUrl != null)
              Container(
                width: inner * (_logoShare + 0.04),
                height: inner * (_logoShare + 0.04),
                color: style.background,
                padding: EdgeInsets.all(inner * 0.02),
                child: Image.network(logoUrl!, fit: BoxFit.contain),
              ),
          ],
        ),
      );
    });
  }
}

/// Renders the code to a 2048px PNG in the temp folder and returns its path.
Future<String> renderQrPng({required String data, required QrStyle style, String? logoUrl, required String fileName}) async {
  const size = 2048.0;
  const margin = size * _marginShare;
  const inner = size - 2 * margin;

  ui.Image? logo;
  if (logoUrl != null) {
    final response = await http.get(Uri.parse(logoUrl));
    if (response.statusCode == 200) {
      final codec = await ui.instantiateImageCodec(response.bodyBytes, targetWidth: 512);
      logo = (await codec.getNextFrame()).image;
    }
  }

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), Paint()..color = style.background);
  canvas.save();
  canvas.translate(margin, margin);
  QrPainter(
    data: data,
    version: QrVersions.auto,
    errorCorrectionLevel: logo != null ? QrErrorCorrectLevel.H : QrErrorCorrectLevel.Q,
    eyeStyle: style.eyeStyle,
    dataModuleStyle: style.moduleStyle,
    gapless: true,
  ).paint(canvas, const Size(inner, inner));
  canvas.restore();

  if (logo != null) {
    // A plain patch behind the logo so no modules show through transparent pixels.
    const patch = inner * (_logoShare + 0.04);
    const box = inner * _logoShare;
    canvas.drawRect(
      Rect.fromCenter(center: const Offset(size / 2, size / 2), width: patch, height: patch),
      Paint()..color = style.background,
    );
    final scale = box / (logo.width > logo.height ? logo.width : logo.height);
    final w = logo.width * scale;
    final h = logo.height * scale;
    canvas.drawImageRect(
      logo,
      Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
      Rect.fromCenter(center: const Offset(size / 2, size / 2), width: w, height: h),
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${(await getTemporaryDirectory()).path}/$fileName');
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file.path;
}
