import 'package:gamevault/utils/format_utils.dart';

// This file Represents single game, this will match the JSON returned by /api/games.
class Game {
  final String id;
  final String title;
  final String description;
  final String genre;
  final String platform;
  final double price;
  final double rating;
  final DateTime? releaseDate;
  final String coverImage;
  final String purchaseUrl;
  final bool isUpcoming;

  const Game({
    required this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.platform,
    required this.price,
    required this.rating,
    required this.releaseDate,
    required this.coverImage,
    required this.purchaseUrl,
    required this.isUpcoming,
  });



  //Following function will builds a Game from the JSON map
  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['_id'] as String,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    genre: json['genre'] as String? ?? 'Other',
    platform: json['platform'] as String? ?? 'PS5',
    price: (json['price'] as num?)?.toDouble() ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    releaseDate: json['releaseDate'] != null
        ? DateTime.tryParse(json['releaseDate'] as String)
        : null,
    coverImage: json['coverImage'] as String? ?? '',
    purchaseUrl: json['purchaseUrl'] as String? ?? '',
    isUpcoming: json['isUpcoming'] as bool? ?? false,
  );

  //This function will converts the details back to JSON
  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'description': description,
    'genre': genre,
    'platform': platform,
    'price': price,
    'rating': rating,
    'releaseDate': releaseDate?.toIso8601String(),
    'coverImage': coverImage,
    'purchaseUrl': purchaseUrl,
    'isUpcoming': isUpcoming,
  };

  // Text which will show on cards and the details page
  String get priceLabel => price == 0 ? 'Free' : '\$${price.toStringAsFixed(2)}';
  String get releaseDateLabel => formatDate(releaseDate);

  // Release date - remaining days
  int? get daysUntilRelease {
    final date = releaseDate;
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final target = DateTime.utc(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }

  // Countdown text displays on the Upcoming screen
  String get countdownLabel {
    final days = daysUntilRelease;
    if (days == null) return 'Release date TBA';
    if (days > 1) return 'In $days days';
    if (days == 1) return 'Tomorrow';
    if (days == 0) return 'Releases today';
    return 'Out now';
  }
}