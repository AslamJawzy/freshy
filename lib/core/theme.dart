import 'package:flutter/material.dart';

/// FRESHY colours: fresh green + orange (fruit colours).
class AppTheme {
  AppTheme._();

  static const Color green = Color(0xFF2E7D32);
  static const Color orange = Color(0xFFFF9800);

  static ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: green, secondary: orange),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: green,
      secondary: orange,
      brightness: Brightness.dark,
    ),
  );
}
