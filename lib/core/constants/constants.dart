// lib/core/utils/constants.dart
import 'dart:ui';

class AppConstants {
  // --- ADD THIS ---
  // Use 10.0.2.2 for the Android emulator to connect to your host machine's localhost
  // For an iOS simulator, you can use 'http://localhost:5000'
  // For a real device, use your computer's network IP (e.g., 'http://192.168.1.10:5000')
  static const String baseUrl = 'http://10.0.2.2:5000/api'; 
  // -----------

  // API URLs (replace with your backend)
  // static const String baseUrl = 'https://your-api.com'; // This was the original
  static const String apiVersion = '/api/v1'; // We can ignore this for now
  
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