// The customer's main screen: bottom navigation between the tabs.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/providers/wishlist_provider.dart';
import 'package:gamevault/screens/games/all_games_screen.dart';
import 'package:gamevault/screens/home/home_tab.dart';
import 'package:gamevault/screens/upcoming/upcoming_screen.dart';
import 'package:gamevault/screens/wishlist/wishlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<Widget> _tabs = const [
    HomeTab(),
    AllGamesScreen(),
    UpcomingScreen(),
    WishlistScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load games, news and wishlist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GamesProvider>().loadGames();
      context.read<NewsProvider>().loadNews();
      context.read<WishlistProvider>().loadWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.sports_esports_outlined),
              selectedIcon: Icon(Icons.sports_esports),
              label: 'Games'),
          NavigationDestination(
              icon: Icon(Icons.upcoming_outlined),
              selectedIcon: Icon(Icons.upcoming),
              label: 'Upcoming'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Wishlist'),
        ],
      ),
    );
  }
}