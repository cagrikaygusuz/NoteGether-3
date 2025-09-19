import 'package:flutter/material.dart';

ThemeData buildLightTheme() {
  const Color primaryColor = Color(0xFF5C6AC4);
  const Color surfaceColor = Color(0xFFF5F7FA);

  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.light,
    primary: primaryColor,
    surface: surfaceColor,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: surfaceColor,
    useMaterial3: true,
    textTheme: _buildTextTheme(scheme, Typography.material2021().black),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      elevation: 0,
      foregroundColor: scheme.onSurface,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(120, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

TextTheme _buildTextTheme(ColorScheme scheme, TextTheme base) {
  return base.copyWith(
    titleLarge: base.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    ),
    bodyLarge: base.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
    bodyMedium: base.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
  );
}
