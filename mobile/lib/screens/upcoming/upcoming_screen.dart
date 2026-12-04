
//  This file returns One screen with two tabs: upcoming games and news.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/screens/games/game_details_screen.dart';
import 'package:gamevault/screens/news/news_details_screen.dart';
import 'package:gamevault/widgets/cover_image.dart';
import 'package:gamevault/widgets/news_card.dart';
import 'package:gamevault/widgets/state_views.dart';

class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Upcoming & News'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Upcoming Games'), Tab(text: 'News')],
          ),
        ),
        body: const TabBarView(children: [_UpcomingGamesTab(), _NewsTab()]),
      ),
    );
  }
}

// Upcoming games list
class _UpcomingGamesTab extends StatelessWidget {
  const _UpcomingGamesTab();

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GamesProvider>();
    final upcoming = games.upcomingGames;

    if (games.isLoading && games.allGames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (games.errorMessage != null && games.allGames.isEmpty) {
      return ErrorRetryView(message: games.errorMessage!, onRetry: games.loadGames);
    }
    if (upcoming.isEmpty) {
      return const EmptyView(message: 'No upcoming games announced yet.');
    }

    return RefreshIndicator(
      onRefresh: games.loadGames,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: upcoming.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _UpcomingTile(game: upcoming[index]),
      ),
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  final Game game;

  const _UpcomingTile({required this.game});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => GameDetailsScreen.open(context, game),
        child: Row(
          children: [
            SizedBox(width: 90, height: 120, child: CoverImage(url: game.coverImage)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(game.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${game.platform} • ${game.genre}',
                        style: const TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 4),
                    Text(game.releaseDateLabel,
                        style: const TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 8),
                    // Countdown pill, e.g. "In 45 days"
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(game.countdownLabel,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//News
class _NewsTab extends StatelessWidget {
  const _NewsTab();

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();

    if (news.isLoading && news.articles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (news.errorMessage != null && news.articles.isEmpty) {
      return ErrorRetryView(message: news.errorMessage!, onRetry: news.loadNews);
    }
    if (news.articles.isEmpty) {
      return const EmptyView(message: 'No news yet. Check back soon!');
    }

    return RefreshIndicator(
      onRefresh: news.loadNews,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: news.articles.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final article = news.articles[index];
          return NewsCard(
            article: article,
            onTap: () => NewsDetailsScreen.open(context, article),
          );
        },
      ),
    );
  }
}