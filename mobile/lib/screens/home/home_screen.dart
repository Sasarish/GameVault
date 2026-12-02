// This is customer home page.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('GameVault'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Center(child: Text('Welcome, ${auth.user?.username}! (customer)')),
    );
  }
}