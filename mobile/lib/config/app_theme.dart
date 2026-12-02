// The design was inspired by playstation store dark blue theme
import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Color(0xFF151B30);
  static const Color primary = Color(0xFF0070D1);
  static const Color textSecondary = Color(0xFF9AA4BF);

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: surface,
    ),
  );
}