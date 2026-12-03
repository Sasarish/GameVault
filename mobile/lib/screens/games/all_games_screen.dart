// List of all  games with a search and filter
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/screens/games/game_details_screen.dart';
import 'package:gamevault/widgets/game_card.dart';
import 'package:gamevault/widgets/state_views.dart';

class AllGamesScreen extends StatefulWidget {
  const AllGamesScreen({super.key});

  @override
  State<AllGamesScreen> createState() => _AllGamesScreenState();
}

class _AllGamesScreenState extends State<AllGamesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedGenre;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GamesProvider>();
    final results = games.filterReleased(query: _query, genre: _selectedGenre);

    return Scaffold(
      appBar: AppBar(title: const Text('All Games')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search games',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          //  Filter option
          if (games.genres.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: games.genres.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final genre = games.genres[index];
                  final selected = genre == _selectedGenre;
                  return ChoiceChip(
                    label: Text(genre),
                    selected: selected,
                    selectedColor: AppTheme.primary,
                    onSelected: (_) =>
                        setState(() => _selectedGenre = selected ? null : genre),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(games, results)),
        ],
      ),
    );
  }

  Widget _buildBody(GamesProvider games, List results) {
    if (games.isLoading && games.allGames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (games.errorMessage != null && games.allGames.isEmpty) {
      return ErrorRetryView(message: games.errorMessage!, onRetry: games.loadGames);
    }
    if (results.isEmpty) {
      return const EmptyView(message: 'No games match your search.');
    }
    // Pull down will refresh game list
    return RefreshIndicator(
      onRefresh: games.loadGames,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.62,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final game = results[index];
          return GameCard(
            game: game,
            onTap: () => GameDetailsScreen.open(context, game),
          );
        },
      ),
    );
  }
}