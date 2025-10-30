import 'dart:ui';

class AppConstants {
  // API URLs (replace with your backend)
  static const String baseUrl = 'https://your-api.com';
  static const String apiVersion = '/api/v1';
  
  // Asset paths
  static const String logoPath = 'assets/images/logo.png';
  
  // Gradient colors
  static const purpleGradient = [Color(0xFF667eea), Color(0xFF764ba2)];
  static const pinkGradient = [Color(0xFFf093fb), Color(0xFFf5576c)];
  static const tealGradient = [Color(0xFF4ECDC4), Color(0xFF44A08D)];
  
  // Padding values
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  // Border radius
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  
  // Animation durations
  static const Duration shortDuration = Duration(milliseconds: 200);
  static const Duration mediumDuration = Duration(milliseconds: 400);
  static const Duration longDuration = Duration(milliseconds: 800);
}
