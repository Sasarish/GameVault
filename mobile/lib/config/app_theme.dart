// The design was inspired by playstation store dark blue theme
import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Color(0xFF151B30);
  static const Color primary = Color(0xFF0070D1);
  static const Color textSecondary = Color(0xFF9AA4BF);

  // input boxes design
  static InputDecoration inputDecoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: surface,
    ),
  );
}