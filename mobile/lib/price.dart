/// Prices as Turkish owners write them. Same rules as the web panel (frontend/app/utils/price.ts).
library;

String _group(String digits) {
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}

/// 120 -> "120", 87.5 -> "87,50", 1250 -> "1.250". Decimals only when non-zero.
String formatAmount(double value) {
  final cents = (value * 100).round();
  final whole = _group((cents ~/ 100).toString());
  final rest = cents % 100;
  return rest == 0 ? whole : '$whole,${rest.toString().padLeft(2, '0')}';
}

String formatPrice(double value) => '${formatAmount(value)} ₺';

/// "87,50" -> 87.5, "1.250" -> 1250, "1.250,50" -> 1250.5, "12.5" -> 12.5, "" -> null.
/// Throws [FormatException] when the text is not a price.
double? parsePrice(String raw) {
  var text = raw.replaceAll(RegExp(r'\s|₺|tl', caseSensitive: false), '');
  if (text.isEmpty) return null;

  if (text.contains(',')) {
    text = text.replaceAll('.', '').replaceFirst(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text)) {
    text = text.replaceAll('.', '');
  }

  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) throw const FormatException(priceError);
  final value = double.parse(text);
  if (value >= 100000000) throw const FormatException(priceError);
  return value;
}

const priceError = 'Fiyatı sayı olarak yazın. Örnek: 120 veya 87,50';
