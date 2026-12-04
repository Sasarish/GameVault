// This file display Shows an image from a URL with a spinner while loading
import 'package:flutter/material.dart';
import 'package:gamevault/config/app_theme.dart';

class CoverImage extends StatelessWidget {
  final String url;

  const CoverImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppTheme.background,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(strokeWidth: 2),
        );
      },
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    color: AppTheme.background,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined,
        size: 36, color: AppTheme.textSecondary),
  );
}