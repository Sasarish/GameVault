// This is admin list row
import 'package:flutter/material.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/widgets/cover_image.dart';

class AdminListTile extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  // small label ex :  "UPCOMING"
  final String? badge;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminListTile({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(width: 64, height: 64, child: CoverImage(url: imageUrl)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  if (badge != null) ...[
                    const SizedBox(height: 4),
                    Text(badge!,
                        style: const TextStyle(
                            color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ),
            IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}