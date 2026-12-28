import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const sage = Color(0xFF6F8973);
  static const pastelGreen = Color(0xFFC9D8C2);
  static const cream = Color(0xFFF7F4EA);
  static const white = Color(0xFFFFFFFF);

  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: sage,
      brightness: Brightness.light,
      surface: cream,
    ),
    scaffoldBackgroundColor: cream,
    cardTheme: const CardThemeData(
      color: white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: sage,
      brightness: Brightness.dark,
      surface: const Color(0xFF1E2B22),
    ),
    scaffoldBackgroundColor: const Color(0xFF17231B),
    cardTheme: const CardThemeData(
      color: Color(0xFF26372C),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}
