// This file returns a banner taht appears above the navigation bar when the app is showing saved data.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/providers/connectivity_provider.dart';
import 'package:gamevault/providers/games_provider.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final showingSaved = context.watch<GamesProvider>().isShowingSavedData;

    if (isOnline && !showingSaved) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: Colors.orange.shade800,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            isOnline
                ? 'Cannot reach the server. Showing saved data.'
                : 'You are offline. Showing saved data.',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}