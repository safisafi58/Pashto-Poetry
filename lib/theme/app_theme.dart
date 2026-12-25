import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const pink = Color(0xFFE84393);
  static const purple = Color(0xFF8E44AD);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: pink,
      brightness: brightness,
      primary: pink,
      secondary: purple,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF15111B) : const Color(0xFFFFF5FA),
      textTheme: GoogleFonts.notoNaskhArabicTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : const Color(0xFF2D1B2E),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: isDark ? const Color(0xFF2B2030) : Colors.white.withValues(alpha: .82),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }
}
