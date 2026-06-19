import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        _sectionHeader('App Info'),
        _tile(
          icon: Icons.catching_pokemon,
          iconColor: const Color(0xFFEF5350),
          title: 'PokéDex',
          subtitle: 'Version 1.0.0',
        ),
        _tile(
          icon: Icons.api,
          iconColor: Colors.blue,
          title: 'Data Source',
          subtitle: 'https://pokeapi.co/api/v2/pokemon/',
        ),
        const Divider(height: 32),
        _sectionHeader('Favorites'),
        _tile(
          icon: Icons.favorite,
          iconColor: Colors.pink,
          title: 'Saved Favorites',
          subtitle: '${context.watch<FavoritesProvider>().favoriteIds.length} Pokémon',
        ),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.red),
          ),
          title: const Text('Clear All Favorites'),
          onTap: () => _confirmClear(context),
        ),
        const Divider(height: 32),
        _sectionHeader('About'),
        _tile(
          icon: Icons.code,
          iconColor: Colors.teal,
          title: 'Built with Flutter',
          subtitle: 'Challenge SEAL Mobile — Batch 2 2026',
        ),
        _tile(
          icon: Icons.data_object,
          iconColor: Colors.indigo,
          title: 'PokéAPI',
          subtitle: 'Free Pokémon data API',
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Colors.grey,
      ),
    ),
  );

  Widget _tile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Favorites'),
        content: const Text(
          'Are you sure you want to remove all saved Pokémon?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final favs = context.read<FavoritesProvider>();
              for (final id in favs.favoriteIds.toList()) {
                favs.toggle(id);
              }
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
