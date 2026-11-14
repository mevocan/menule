import 'package:flutter/material.dart';

/// "Adisyon and three pens", the web panel's design (.claude/design/plan.md).
/// Blue ballpoint = owner actions, yellow highlighter = uncertain, red pen = errors. Light only.
abstract final class C {
  static const paper = Color(0xFFFFFFFF);
  static const carbon = Color(0xFFF2F4FA);
  static const graphite = Color(0xFF26292E);
  static const graphite2 = Color(0xFF5F6670);
  static const lineStrong = Color(0xFF7D8696);
  static const rule = Color(0xFFC7D0EC);
  static const ink = Color(0xFF1D3AB0);
  static const inkPress = Color(0xFF152A85);
  static const inkWash = Color(0xFFE7EBFA);
  static const marker = Color(0xFFFFE14D);
  static const markerEdge = Color(0xFFC9A400);
  static const redpen = Color(0xFFC4231B);
  static const redpenWash = Color(0xFFFCECEA);
}

/// Archivo is variable: weight and width go through font variations, not FontWeight alone.
TextStyle archivo(double size, {double weight = 400, double width = 100, Color color = C.graphite, double? height}) =>
    TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      height: height,
      color: color,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight), FontVariation('wdth', width)],
    );

/// Condensed headings, from shop-sign lettering.
TextStyle heading(double size, {double weight = 750, Color color = C.graphite}) =>
    archivo(size, weight: weight, width: 72, color: color, height: 1.15);

abstract final class T {
  static final wordmark = heading(20, weight: 800);
  static final h1 = heading(30);
  static final h2 = heading(22, weight: 700);
  static final body = archivo(16, height: 1.5);
  static final item = archivo(17, weight: 550, height: 1.4);
  static final small = archivo(14, color: C.graphite2, height: 1.43);
  static final label = archivo(14, weight: 600, height: 1.43);
  static final button = archivo(16, weight: 650);
}

ThemeData buildTheme() {
  final control = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: C.lineStrong),
  );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Archivo',
    scaffoldBackgroundColor: C.paper,
    colorScheme: const ColorScheme.light(
      primary: C.ink,
      onPrimary: C.paper,
      secondary: C.ink,
      surface: C.paper,
      onSurface: C.graphite,
      error: C.redpen,
      outline: C.lineStrong,
      outlineVariant: C.rule,
      surfaceContainerHighest: C.carbon,
    ),
    textTheme: TextTheme(bodyLarge: T.body, bodyMedium: T.body, bodySmall: T.small, labelLarge: T.button),
    appBarTheme: AppBarTheme(
      backgroundColor: C.paper,
      surfaceTintColor: C.paper,
      foregroundColor: C.graphite,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: const Border(bottom: BorderSide(color: C.rule)),
      titleTextStyle: T.wordmark,
    ),
    dividerTheme: const DividerThemeData(color: C.rule, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: control,
      enabledBorder: control,
      focusedBorder: control.copyWith(borderSide: const BorderSide(color: C.ink, width: 2)),
      errorBorder: control.copyWith(borderSide: const BorderSide(color: C.redpen)),
      focusedErrorBorder: control.copyWith(borderSide: const BorderSide(color: C.redpen, width: 2)),
      errorStyle: archivo(14, color: C.redpen),
      helperStyle: T.small,
      hintStyle: archivo(16, color: C.lineStrong),
      helperMaxLines: 3,
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.ink,
        foregroundColor: C.paper,
        disabledBackgroundColor: C.carbon,
        disabledForegroundColor: C.graphite2,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: buttonShape,
        textStyle: T.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.ink,
        side: const BorderSide(color: C.ink, width: 1.5),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: buttonShape,
        textStyle: T.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: C.ink,
        minimumSize: const Size(0, 44),
        textStyle: archivo(16, weight: 600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.graphite,
      contentTextStyle: archivo(15, color: C.paper),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: C.paper,
      surfaceTintColor: C.paper,
      showDragHandle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.paper,
      surfaceTintColor: C.paper,
      indicatorColor: C.inkWash,
      labelTextStyle: WidgetStatePropertyAll(archivo(13, weight: 600)),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: C.paper, surfaceTintColor: C.paper),
  );
}

/// A short status line under a form or section: the red pen for errors, the blue pen otherwise.
class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.error = true});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: error ? C.redpenWash : C.inkWash,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(message, style: archivo(15, color: error ? C.redpen : C.ink, height: 1.4)),
      );
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
