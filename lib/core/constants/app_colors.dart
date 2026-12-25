import 'package:flutter/material.dart';

/// Palet warna resmi aplikasi ENERGIA
/// Mengikuti spesifikasi: Futuristic Eco-City & Isometric 3D aesthetic
class AppColors {
  // Private constructor agar tidak bisa diinstansiasi
  AppColors._();

  // Primary Brand Colors
  static const Color forestGreen = Color(0xFF123D2B);
  static const Color primaryGreen = Color(0xFF168653);
  static const Color emeraldGreen = Color(0xFF25B879);
  static const Color softMint = Color(0xFFDDF5E8);

  // Background & Surface
  static const Color background = Color(0xFFF5F8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF5F0);
  static const Color cardBorder = Color(0xFFE0EBE3);

  // Accent & Dark Colors
  static const Color darkNavy = Color(0xFF172B3A);
  static const Color primaryText = Color(0xFF20352B);
  static const Color secondaryText = Color(0xFF819087);
  static const Color orangeAccent = Color(0xFFFFB547);
  static const Color errorRed = Color(0xFFE65B5B);

  // Additional helper accents
  static const Color solarYellow = Color(0xFFFFC043);
  static const Color windCyan = Color(0xFF38B6FF);
  static const Color hydroBlue = Color(0xFF2979FF);
  static const Color batteryPurple = Color(0xFF8E44AD);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGreen, emeraldGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [forestGreen, Color(0xFF1A5A3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [forestGreen, Color(0xFF0D281C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardAccentGradient = LinearGradient(
    colors: [Color(0xFFE8F7EE), Color(0xFFD3EEDF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

