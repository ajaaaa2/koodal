import 'package:flutter/material.dart';

class AppTheme {
  // --- Modern Neutral Palette ---
  static const Color primaryColor = Color(0xFF8E7CFF); // soft violet accent
  static const Color backgroundColor = Color(0xFF121212); // dark charcoal
  static const Color surfaceColor = Color(0xFF1E1E1E); // elevated surface
  static const Color cardColor = Color(0xFF1F1F1F); // subtle contrast
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9E9E9E); // muted gray
  static const Color accentGradientStart = Color(0xFF8E7CFF);
  static const Color accentGradientEnd = Color(0xFFB388FF);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: primaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        onPrimary: textPrimary,
        onSurface: textPrimary,
        onBackground: textPrimary,
      ),

      // --- APP BAR ---
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),

      // --- CARDS ---
      cardTheme: CardThemeData(
        color: cardColor.withOpacity(0.8),
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // smooth modern edges
        ),
        margin: const EdgeInsets.all(12),
      ),

      // --- BUTTONS ---
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 79, 79, 82),
          foregroundColor: textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 4,
          shadowColor: primaryColor.withOpacity(0.4),
        ),
      ),

      // --- TEXT ---
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16, height: 1.6),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14, height: 1.5),
        labelSmall: TextStyle(
          color: textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),

      // --- INPUTS ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor.withOpacity(0.7),
        hintStyle: const TextStyle(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),

      // --- ICONS & DIVIDERS ---
      iconTheme: const IconThemeData(color: textSecondary, size: 22),
      dividerColor: Colors.white12,

      // --- CHIPS / TAGS ---
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryColor.withOpacity(0.8),
        labelStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
