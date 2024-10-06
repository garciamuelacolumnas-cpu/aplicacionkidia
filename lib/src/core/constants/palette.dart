import 'package:flutter/material.dart';

class Palette {
  static const MaterialColor primaryColor = MaterialColor(
    _primaryColorPrimaryValue,
    <int, Color>{
      50: Color(0xFFE0EAF4),
      100: Color(0xFFB3CAE4),
      200: Color(0xFF80A7D3),
      300: Color(0xFF4D84C2),
      400: Color(0xFF2669B5),
      500: Color(_primaryColorPrimaryValue),
      600: Color(0xFF003EA5),
      700: Color(0xFF00359B),
      800: Color(0xFF002D91),
      900: Color(0xFF001F80),
    },
  );
  static const int _primaryColorPrimaryValue = 0xFF004AAD;
  static const Color secondaryColor = Colors.white;
}
