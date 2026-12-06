// This is the admin's start page
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/providers/auth_provider.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/screens/admin/game_form_screen.dart';
import 'package:gamevault/screens/admin/news_form_screen.dart';
import 'package:gamevault/widgets/logout_button.dart';

class AdminOverviewTab extends StatelessWidget {
  const AdminOverviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GamesProvider>();
    final news = context.watch<NewsProvider>();
    final username = context.watch<AuthProvider>().user?.username ?? 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard'), actions: const [LogoutButton()]),
      body: RefreshIndicator(
        // Pull down will reload  lists
        onRefresh: () async {
          await context.read<GamesProvider>().loadGames();
          if (context.mounted) await context.read<NewsProvider>().loadNews();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text('Welcome, $username',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Manage the game library and news.',
                style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                      label: 'Total games',
                      value: games.allGames.length,
                      icon: Icons.sports_esports),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                      label: 'Released',
                      value: games.releasedGames.length,
                      icon: Icons.check_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                      label: 'Upcoming',
                      value: games.upcomingGames.length,
                      icon: Icons.upcoming),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                      label: 'News articles',
                      value: news.articles.length,
                      icon: Icons.newspaper),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Quick actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameFormScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add a game'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NewsFormScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add a news article'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;

  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(height: 12),
          Text('$value', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}