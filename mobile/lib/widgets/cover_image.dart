// This widget will shows an image from a URL
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gamevault/config/app_theme.dart';

class CoverImage extends StatelessWidget {
  final String url;

  const CoverImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      // Spinner while the image loads
      placeholder: (context, url) => Container(
        color: AppTheme.background,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(strokeWidth: 2),
      ),
      // Error Icon if it cannot be loaded and is not saved yet
      errorWidget: (context, url, error) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    color: AppTheme.background,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined,
        size: 36, color: AppTheme.textSecondary),
  );
}