// This is the customer's main screen:
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/providers/connectivity_provider.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/providers/wishlist_provider.dart';
import 'package:gamevault/screens/games/all_games_screen.dart';
import 'package:gamevault/screens/home/home_tab.dart';
import 'package:gamevault/screens/upcoming/upcoming_screen.dart';
import 'package:gamevault/screens/wishlist/wishlist_screen.dart';
import 'package:gamevault/widgets/offline_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0; // which tab is selected
  late final ConnectivityProvider _connectivity;

  final List<Widget> _tabs = const [
    HomeTab(),
    AllGamesScreen(),
    UpcomingScreen(),
    WishlistScreen(),
  ];

  @override
  void initState() {
    super.initState();

    _connectivity = context.read<ConnectivityProvider>();
    _connectivity.addReconnectListener(_refreshAll);

    // This fuction will load everything once
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAll());
  }

  @override
  void dispose() {
    _connectivity.removeReconnectListener(_refreshAll);
    super.dispose();
  }

  // LThis function will loads games and news, and syncs the wishlist
  void _refreshAll() {
    if (!mounted) return;
    context.read<GamesProvider>().loadGames();
    context.read<NewsProvider>().loadNews();
    context.read<WishlistProvider>().loadWishlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OfflineBanner(),
          NavigationBar(
            backgroundColor: AppTheme.surface,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home'),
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
        ],
      ),
    );
  }
}