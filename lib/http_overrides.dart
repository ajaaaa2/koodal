// lib/http_overrides.dart
import 'dart:io';
import 'package:flutter/foundation.dart'; // Import kDebugMode

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
          // Only allow this for local development in debug mode
          final bool isLocalHost = (host == '10.0.2.2' || host == 'localhost');
          if (kDebugMode && isLocalHost) {
            return true;
          }
          // For all other cases, use the default validation
          return false;
        };
  }
}