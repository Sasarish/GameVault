import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/providers/auth_provider.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Log out',
      icon: const Icon(Icons.logout),
      onPressed: () => context.read<AuthProvider>().logout(),
    );
  }
}