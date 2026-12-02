// This scrren will Shown for a moment while the app checks for a saved login.
import 'package:flutter/material.dart';
import 'package:gamevault/config/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Icon(Icons.sports_esports, size: 80, color: AppTheme.primary),
      ),
    );
  }
}