// This file displays every game for the admin include with search, edit and delete.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/screens/admin/game_form_screen.dart';
import 'package:gamevault/utils/dialogs.dart';
import 'package:gamevault/widgets/admin_list_tile.dart';
import 'package:gamevault/widgets/app_search_field.dart';
import 'package:gamevault/widgets/logout_button.dart';
import 'package:gamevault/widgets/state_views.dart';

class ManageGamesTab extends StatefulWidget {
  const ManageGamesTab({super.key});

  @override
  State<ManageGamesTab> createState() => _ManageGamesTabState();
}

class _ManageGamesTabState extends State<ManageGamesTab> {
  String _query = '';

  // Opens the form
  Future<void> _openForm([Game? game]) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => GameFormScreen(game: game)),
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _delete(Game game) async {
    final provider = context.read<GamesProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await confirmDelete(context, game.title);
    if (!confirmed) return;

    final error = await provider.deleteGame(game.id);
    messenger.showSnackBar(SnackBar(content: Text(error ?? '"${game.title}" deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GamesProvider>();
    final q = _query.trim().toLowerCase();
    final results =
    games.allGames.where((g) => q.isEmpty || g.title.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Games'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null, // several tabs have a button, so no shared hero tag
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add game'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppSearchField(
              hint: 'Search games',
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(child: _buildBody(games, results)),
        ],
      ),
    );
  }

  Widget _buildBody(GamesProvider games, List<Game> results) {
    if (games.isLoading && games.allGames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (games.errorMessage != null && games.allGames.isEmpty) {
      return ErrorRetryView(message: games.errorMessage!, onRetry: games.loadGames);
    }
    if (games.allGames.isEmpty) {
      return const EmptyView(message: 'No games yet.\nTap "Add game" to create the first one.');
    }
    if (results.isEmpty) {
      return const EmptyView(message: 'No games match your search.');
    }

    return RefreshIndicator(
      onRefresh: games.loadGames,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        // Extra bottom space so the button never covers the last row
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final game = results[index];
          return AdminListTile(
            imageUrl: game.coverImage,
            title: game.title,
            subtitle: '${game.platform} • ${game.genre}',
            badge: game.isUpcoming ? 'UPCOMING' : null,
            onEdit: () => _openForm(game),
            onDelete: () => _delete(game),
          );
        },
      ),
    );
  }
}