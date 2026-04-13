import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Dark palette
  static const _darkBackground = Color(0xFF121212);
  static const _darkSurface = Color(0xFF1E1E1E);
  static const _darkPrimary = Color(0xFF4FC3F7);
  static const _darkMuted = Color(0xFFAAAAAA);

  // Light palette
  static const _lightBackground = Color(0xFFF5F5F5);
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightPrimary = Color(0xFF0284C7);

  // Shared
  static const baseCurrencyBgDark = Color(0xFF1A2A3A);
  static const baseCurrencyBgLight = Color(0xFFE0F2FE);
  static const baseCurrencyBorder = Color(0xFF4FC3F7);
  static const offlineBanner = Color(0xFFB45309);
  static const errorColor = Color(0xFFFF6B6B);

  static TextTheme _textTheme(Color onSurface) {
    return TextTheme(
      bodyLarge: GoogleFonts.notoSans(color: onSurface),
      bodyMedium: GoogleFonts.notoSans(color: onSurface),
      bodySmall: GoogleFonts.notoSans(color: onSurface),
      titleLarge: GoogleFonts.notoSans(color: onSurface, fontWeight: FontWeight.bold),
      titleMedium: GoogleFonts.notoSans(color: onSurface),
      titleSmall: GoogleFonts.notoSans(color: onSurface),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: _darkPrimary,
        surface: _darkSurface,
        error: errorColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      textTheme: _textTheme(Colors.white),
    );
  }

  static ThemeData get light {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBackground,
      colorScheme: const ColorScheme.light(
        primary: _lightPrimary,
        surface: _lightSurface,
        error: errorColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _lightSurface,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      textTheme: _textTheme(Colors.black87),
    );
  }

  /// Muted text color for a given context
  static Color mutedColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? _darkMuted
        : Colors.black54;
  }
}
