import 'package:flutter/material.dart';

class AppTheme {
  // --- VALORANT Inspired Palette ---
  static const Color primaryColor = Color(0xFFFF4655); // Valorant Red
  static const Color backgroundColor = Color(
    0xFF0F1923,
  ); // Valorant Dark Blue/Black
  static const Color surfaceColor = Color(0xFF1B2733); // Valorant Grey
  static const Color cardColor = Color(
    0xFF1B2733,
  ); // Using surface color for cards
  static const Color textPrimary = Color(
    0xFFECE8E1,
  ); // Valorant Beige/Off-white
  static const Color textSecondary = Color(0xFF768079); // Muted Grey
  // ---

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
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
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false, // Valorant UI is often left-aligned
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20, // Slightly larger
          fontWeight: FontWeight.bold, // Bolder
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        // Sharper edges
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          // Sharper edges for buttons
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          // Sharper edges for inputs
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: textSecondary),
        prefixIconColor: textSecondary,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold, // Bolder
        ),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        // Good for small UI elements, like "1h ago"
        labelSmall: TextStyle(
          color: textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      // Fix for other UI elements
      iconTheme: const IconThemeData(color: textSecondary),
      dividerColor: surfaceColor,
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryColor,
        labelStyle: const TextStyle(color: textPrimary),
        secondaryLabelStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
