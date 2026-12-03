// The Home tab
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/providers/auth_provider.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/screens/games/game_details_screen.dart';
import 'package:gamevault/widgets/game_card.dart';
import 'package:gamevault/widgets/state_views.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GamesProvider>();
    final username = context.watch<AuthProvider>().user?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('GameVault'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: _buildBody(context, games, username),
    );
  }

  Widget _buildBody(BuildContext context, GamesProvider games, String username) {
    if (games.isLoading && games.allGames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (games.errorMessage != null && games.allGames.isEmpty) {
      return ErrorRetryView(message: games.errorMessage!, onRetry: games.loadGames);
    }
    if (games.allGames.isEmpty) {
      return const EmptyView(message: 'No games yet. Check back soon!');
    }

    return RefreshIndicator(
      onRefresh: games.loadGames,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Hi, $username',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          _GameSection(title: 'Top Rated', games: games.topRated),
          _GameSection(title: 'New Releases', games: games.newReleases),
          _GameSection(title: 'Coming Soon', games: games.upcomingGames),
        ],
      ),
    );
  }
}

// Game cards (Row)
class _GameSection extends StatelessWidget {
  final String title;
  final List<Game> games;

  const _GameSection({required this.title, required this.games});

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: games.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) => SizedBox(
                width: 150,
                child: GameCard(
                  game: games[index],
                  onTap: () => GameDetailsScreen.open(context, games[index]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}