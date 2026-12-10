import 'package:flutter/material.dart';

/// Notice-specific colours that do not exist in Material's `ColorScheme`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.unreadSurface,
    required this.readSurface,
    required this.iconTile,
    required this.muted,
    required this.skeleton,
  });

  final Color unreadSurface;
  final Color readSurface;
  final Color iconTile;
  final Color muted;
  final Color skeleton;

  @override
  AppTokens copyWith({
    Color? unreadSurface,
    Color? readSurface,
    Color? iconTile,
    Color? muted,
    Color? skeleton,
  }) {
    return AppTokens(
      unreadSurface: unreadSurface ?? this.unreadSurface,
      readSurface: readSurface ?? this.readSurface,
      iconTile: iconTile ?? this.iconTile,
      muted: muted ?? this.muted,
      skeleton: skeleton ?? this.skeleton,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
    );
  }
}
