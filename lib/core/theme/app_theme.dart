import 'package:flutter/material.dart';

import '../constants/app_color.dart';
import 'app_spacing.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          error: AppColors.error,
          surface: AppColors.lightSurface,
          onSurface: AppColors.ink,
          outlineVariant: AppColors.lightBorder,
        );
    return _build(
      scheme,
      background: AppColors.lightBackground,
      snackBackground: AppColors.ink,
      snackForeground: Colors.white,
      snackAction: const Color(0xFFFFB454),
      tokens: const AppTokens(
        unreadSurface: AppColors.primaryLight,
        readSurface: AppColors.lightSurface,
        iconTile: AppColors.primaryLight,
        muted: AppColors.lightMuted,
        skeleton: Color(0xFFDDE3EC),
      ),
    );
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.ink,
          error: AppColors.error,
          surface: AppColors.darkSurface,
          onSurface: const Color(0xFFE8F1F5),
          outlineVariant: AppColors.darkBorder,
        );
    return _build(
      scheme,
      background: AppColors.darkBackground,
      // The day-theme snackbar colour (ink) would vanish on the dark
      // background, so the night theme uses a light snackbar instead.
      snackBackground: const Color(0xFFE8F1F5),
      snackForeground: AppColors.ink,
      snackAction: const Color(0xFF0B6A80),
      tokens: const AppTokens(
        unreadSurface: AppColors.darkUnread,
        readSurface: AppColors.darkSurface,
        iconTile: AppColors.darkUnread,
        muted: AppColors.darkMuted,
        skeleton: Color(0xFF22323E),
      ),
    );
  }

  static ThemeData _build(
    ColorScheme scheme, {
    required Color background,
    required AppTokens tokens,
    required Color snackBackground,
    required Color snackForeground,
    required Color snackAction,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      extensions: [tokens],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBackground,
        contentTextStyle: TextStyle(color: snackForeground),
        actionTextColor: snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.m),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primary,
        // Selected chips sit on `primary`, so their label must use
        // `onPrimary` (light cyan primary in the night theme needs dark text).
        labelStyle: TextStyle(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.unreadSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.s,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.m),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
