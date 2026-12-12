import 'package:material_ui/material_ui.dart';

abstract final class Palette {
  static const paper = Color(0xFFFFF5EC),
      ink = Color(0xFF795C47),
      soft = Color(0xFFA68C75),
      rose = Color(0xFFC47F86),
      blush = Color(0xFFE7B7BD),
      white = Color(0xFFFFFFFF),
      cream = Color(0xFFF6E7DB),
      berry = Color(0xFFA24F5F),
      chocolate = Color(0xFF654332);
  static const washes = [
    Color(0xFFFFE1DF),
    Color(0xFFDFF0E4),
    Color(0xFFFFEAC5),
    Color(0xFFE9E3F6),
  ];
  static const tints = [
    Color(0xFFD88085),
    Color(0xFF72A48C),
    Color(0xFFD79947),
    Color(0xFFA28AC6),
  ];
  static const shadow = [
    BoxShadow(color: Color(0x13775235), blurRadius: 15, offset: Offset(0, 5)),
  ];
}

ThemeData coupleTheme() {
  const colors = ColorScheme.light(
    primary: Palette.rose,
    onPrimary: Palette.white,
    primaryContainer: Palette.blush,
    onPrimaryContainer: Palette.chocolate,
    secondary: Palette.berry,
    onSecondary: Palette.white,
    secondaryContainer: Palette.cream,
    surface: Palette.white,
    onSurface: Palette.ink,
    onSurfaceVariant: Palette.ink,
    surfaceContainer: Palette.cream,
    outline: Palette.soft,
    outlineVariant: Palette.cream,
  );
  final base = ThemeData(
    colorScheme: colors,
    fontFamily: 'ZenMaru',
    useMaterial3: true,
  );
  return base.copyWith(
    scaffoldBackgroundColor: Palette.paper,
    textTheme: base.textTheme.apply(
      bodyColor: Palette.ink,
      displayColor: Palette.chocolate,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(enableFeedback: false),
    ),
    iconTheme: const IconThemeData(color: Palette.ink),
    appBarTheme: const AppBarThemeData(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.chocolate,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'ZenMaru',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Palette.chocolate,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        enableFeedback: false,
        foregroundColor: Palette.berry,
        minimumSize: const Size(48, 48),
        textStyle: font(16),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        enableFeedback: false,
        backgroundColor: Palette.berry,
        foregroundColor: Colors.white,
        textStyle: font(18),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        minimumSize: const Size(60, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Palette.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}

TextStyle font(
  double size, {
  Color color = Palette.ink,
  bool bold = true,
  double space = 0,
}) => TextStyle(
  fontFamily: 'ZenMaru',
  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
  fontSize: size,
  color: color,
  letterSpacing: space,
  height: 1.45,
);
