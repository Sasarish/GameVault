import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/widgets/primary_button.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/providers/wishlist_provider.dart';
import 'package:gamevault/widgets/cover_image.dart';

class GameDetailsScreen extends StatelessWidget {
  final Game game;

  const GameDetailsScreen({super.key, required this.game});


  static void open(BuildContext context, Game game) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameDetailsScreen(game: game)),
    );
  }

  // Button directs to playstation store
  Future<void> _openStore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final uri = Uri.parse(game.purchaseUrl);
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        messenger.showSnackBar(const SnackBar(content: Text('Could not open the store page')));
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open the store page')));
    }
  }

  // This function will adds or removes the game from the wishlist
  Future<void> _toggleWishlist(BuildContext context) async {
    final wishlist = context.read<WishlistProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final wasSaved = wishlist.contains(game.id);

    final result = await wishlist.toggle(game);

    final text = switch (result) {
      WishlistChange.synced => wasSaved ? 'Removed from wishlist' : 'Added to wishlist',
      WishlistChange.savedOffline =>
      'Saved on this device. It will sync when you are back online.',
      WishlistChange.failed => 'Could not update your wishlist',
    };
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final inWishlist = context.watch<WishlistProvider>().contains(game.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(game.title),
        actions: [
          IconButton(
            tooltip: inWishlist ? 'Remove from wishlist' : 'Add to wishlist',
            icon: Icon(
              inWishlist ? Icons.favorite : Icons.favorite_border,
              color: inWishlist ? Colors.redAccent : null,
            ),
            onPressed: () => _toggleWishlist(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Large game image
          SizedBox(height: 320, child: CoverImage(url: game.coverImage)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(game.title,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(game.platform), side: BorderSide.none),
                    Chip(label: Text(game.genre), side: BorderSide.none),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${game.rating.toStringAsFixed(1)} / 10',
                        style: const TextStyle(fontSize: 16)),
                    const Spacer(),
                    Text(
                      game.isUpcoming ? 'Releases ${game.releaseDateLabel}' : game.priceLabel,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (!game.isUpcoming) ...[
                  const SizedBox(height: 4),
                  Text('Released ${game.releaseDateLabel}',
                      style: const TextStyle(color: AppTheme.textSecondary)),
                ],
                const SizedBox(height: 20),
                const Text('About this game',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(game.description, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 24),
                if (game.purchaseUrl.isNotEmpty)
                  PrimaryButton(
                    text: game.isUpcoming
                        ? 'View on PlayStation Store'
                        : 'Buy on PlayStation Store',
                    onPressed: () => _openStore(context),
                  )
                else
                  const Text('Purchase link not available yet.',
                      style: TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

}