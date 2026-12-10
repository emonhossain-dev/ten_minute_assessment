import 'package:flutter/material.dart';

/// Raw palette from the brief. Widgets never use these directly: they read
/// colours from the theme (`ColorScheme` + `AppTokens`).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0891B2);
  static const Color primaryLight = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD5E3EA);
  static const Color lightMuted = Color(0xFF5B6B78);

  static const Color darkBackground = Color(0xFF0B131A);
  static const Color darkSurface = Color(0xFF111E27);
  static const Color darkUnread = Color(0xFF0F3342);
  static const Color darkBorder = Color(0xFF2A3B47);
  static const Color darkMuted = Color(0xFF9AAAB6);
  static const Color darkPrimary = Color(0xFF3CC3DE);
}
