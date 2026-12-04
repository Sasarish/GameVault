// Displays one single news article
import 'package:gamevault/utils/format_utils.dart';

class NewsArticle {
  final String id;
  final String title;
  final String content;
  final String imageUrl;
  final DateTime? createdAt;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.createdAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) => NewsArticle(
    id: json['_id'] as String,
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    // This function will Convert the server's UTC time to the phone's local time
    createdAt: json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'] as String)?.toLocal()
        : null,
  );

  // Converts back to json type
  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'content': content,
    'imageUrl': imageUrl,
    'createdAt': createdAt?.toIso8601String(),
  };

  // Text into date "3 Dec 2026"
  String get dateLabel => formatDate(createdAt, fallback: '');
}