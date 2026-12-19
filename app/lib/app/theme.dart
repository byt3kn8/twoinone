import 'package:material_ui/material_ui.dart';

/// Style tokens from the wireframes. Farm feel, not fintech.
abstract final class FarmColors {
  static const cream = Color(0xFFF7F2E7); // background
  static const leaf = Color(0xFF2F5D3A); // brand green, headings, nav
  static const maize = Color(0xFFE2B23C); // main buttons
  static const alert = Color(0xFFC2412D); // deaths, errors
  static const alertDark = Color(0xFF9A3F1C); // text on alert tints
  static const ink = Color(0xFF2A2418); // body text
}

/// Big tap targets: farmers may have wet or gloved hands.
const double kTapHeight = 56;

/// Both fonts are bundled in assets/fonts (no download at runtime, works
/// offline). They are variable fonts, so the weight is also set as a
/// font variation.
TextStyle _font(String family, double size, FontWeight weight, {double? height}) => TextStyle(
  fontFamily: family,
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  height: height,
  color: FarmColors.ink,
);

TextTheme _textTheme() {
  TextStyle heading(double size) => _font('Fraunces', size, FontWeight.w600, height: 1.2);
  TextStyle body(double size, [FontWeight w = FontWeight.w400]) => _font('Inter', size, w, height: 1.4);
  return TextTheme(
    displaySmall: heading(34),
    headlineMedium: heading(28),
    headlineSmall: heading(24),
    titleLarge: heading(22),
    titleMedium: body(17, FontWeight.w600),
    titleSmall: body(15, FontWeight.w600),
    bodyLarge: body(17),
    bodyMedium: body(15),
    bodySmall: body(13),
    labelLarge: body(16, FontWeight.w600),
    labelMedium: body(13, FontWeight.w500),
    labelSmall: body(12, FontWeight.w500),
  );
}

ThemeData farmTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: FarmColors.leaf,
    onPrimary: Colors.white,
    secondary: FarmColors.maize,
    onSecondary: FarmColors.ink,
    error: FarmColors.alert,
    onError: Colors.white,
    surface: FarmColors.cream,
    onSurface: FarmColors.ink,
  );
  final text = _textTheme();
  const tall = Size.fromHeight(kTapHeight);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: FarmColors.cream,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: FarmColors.cream,
      foregroundColor: FarmColors.leaf,
      elevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(color: FarmColors.leaf),
    ),
    // Main action: maize button with dark text.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FarmColors.maize,
        foregroundColor: FarmColors.ink,
        minimumSize: tall,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FarmColors.leaf,
        minimumSize: tall,
        side: const BorderSide(color: FarmColors.leaf, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: Colors.white,
      indicatorColor: FarmColors.maize.withValues(alpha: 0.35),
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
    ),
    cardTheme: const CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero),
  );
}
