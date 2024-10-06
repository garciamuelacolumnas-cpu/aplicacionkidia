// lib/src/core/themes/app_theme.dart
import 'package:flutter/material.dart';
import '../constants/palette.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light();

    return ThemeData(
      primarySwatch: Palette.primaryColor,
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: Palette.primaryColor,
      ).copyWith(
        secondary: Palette.secondaryColor,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
        backgroundColor: Palette.primaryColor,
        elevation: 0,
      ),
      textTheme: baseTheme.textTheme.copyWith(
        displayLarge: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ), // Título principal
        headlineMedium: const TextStyle(
            fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black),
        headlineSmall: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ), // Título más pequeño (por ejemplo, AppBar)
        titleMedium: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ), // Subtítulo
        titleSmall: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.grey,
        ), // Subtítulo más pequeño
      ),
    );
  }
}
