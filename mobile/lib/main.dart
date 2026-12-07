// App entry point
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/providers/auth_provider.dart';
import 'package:gamevault/screens/admin/admin_dashboard_screen.dart';
import 'package:gamevault/screens/auth/login_screen.dart';
import 'package:gamevault/screens/home/home_screen.dart';
import 'package:gamevault/screens/splash_screen.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/providers/wishlist_provider.dart';
import 'package:gamevault/providers/connectivity_provider.dart';

void main() {
  runApp(
    // MultiProvider handles several providers at once
    MultiProvider(
      providers: [
        // Login state - this restrore the saved login details
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadSavedLogin()),

        ChangeNotifierProxyProvider<AuthProvider, GamesProvider>(
          create: (_) => GamesProvider(),
          update: (_, auth, games) => games!..updateToken(auth.token),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NewsProvider>(
          create: (_) => NewsProvider(),
          update: (_, auth, news) => news!..updateToken(auth.token),
        ),
        ChangeNotifierProxyProvider<AuthProvider, WishlistProvider>(
          create: (_) => WishlistProvider(),
            update: (_, auth, wishlist) => wishlist!..updateSession(auth.token, auth.user?.id),
        ),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: const GameVaultApp(),
    ),
  );
}

class GameVaultApp extends StatelessWidget {
  const GameVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameVault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthGate(),
    );
  }
}

// Role-based routing
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitialising) return const SplashScreen();
    if (!auth.isLoggedIn) return const LoginScreen();
    if (auth.isAdmin) return const AdminDashboardScreen();
    return const HomeScreen();
  }
}