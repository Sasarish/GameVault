// This file returns the customer's personal wishlist.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/providers/wishlist_provider.dart';
import 'package:gamevault/screens/games/game_details_screen.dart';
import 'package:gamevault/widgets/game_card.dart';
import 'package:gamevault/widgets/state_views.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final items = wishlist.items;

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: _buildBody(wishlist, items),
    );
  }

  Widget _buildBody(WishlistProvider wishlist, List<Game> items) {
    if (wishlist.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (wishlist.errorMessage != null && items.isEmpty) {
      return ErrorRetryView(
        message: wishlist.errorMessage!,
        onRetry: wishlist.loadWishlist,
      );
    }
    if (items.isEmpty) {
      return const EmptyView(
        message: 'Your wishlist is empty.\nTap the heart on a game to save it here.',
      );
    }

    // Pull down will refresh the wishlist
    return RefreshIndicator(
      onRefresh: wishlist.loadWishlist,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.62,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final game = items[index];
          return GameCard(
            game: game,
            onTap: () => GameDetailsScreen.open(context, game),
          );
        },
      ),
    );
  }
}