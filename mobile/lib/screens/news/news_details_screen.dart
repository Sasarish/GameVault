
// This file displays single full news article.
import 'package:flutter/material.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/widgets/cover_image.dart';

class NewsDetailsScreen extends StatelessWidget {
  final NewsArticle article;

  const NewsDetailsScreen({super.key, required this.article});

  // Make sure that every screen opens the article the same way
  static void open(BuildContext context, NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewsDetailsScreen(article: article)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('News')),
      body: ListView(
        children: [
          if (article.imageUrl.isNotEmpty)
            SizedBox(height: 220, child: CoverImage(url: article.imageUrl)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.dateLabel.isNotEmpty)
                  Text(article.dateLabel,
                      style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                Text(article.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text(article.content, style: const TextStyle(fontSize: 16, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}