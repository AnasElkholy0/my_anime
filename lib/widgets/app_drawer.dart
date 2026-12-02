import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.selected, required this.onOpenFavourites});
  final String selected;
  final VoidCallback onOpenFavourites;

  @override
  Widget build(BuildContext context) {
    final username = AuthService.instance.currentUsername ?? '';
    return Drawer(child: SafeArea(child: Column(children: [
      const SizedBox(height: 22),
      const CircleAvatar(radius: 34, backgroundColor: Color(0xFF353044), child: Icon(Icons.auto_awesome, color: Color(0xFFB49AFF), size: 32)),
      const SizedBox(height: 12),
      Text('MYANIME', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 2)),
      Text('@$username', style: const TextStyle(color: Colors.white54)),
      const SizedBox(height: 24),
      ListTile(leading: const Icon(Icons.home_outlined), title: const Text('Home'), selected: selected == '/home', onTap: () => context.go('/home')),
      ListTile(leading: const Icon(Icons.favorite_border), title: const Text('Favourites'), selected: selected == '/fav', onTap: onOpenFavourites),
      const Spacer(),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Log out'), onTap: () async { Navigator.of(context).pop(); await AuthService.instance.logOut(); }),
      const SizedBox(height: 12),
    ])));
  }
}
