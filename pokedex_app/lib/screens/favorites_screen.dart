import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_list_item.dart';
import '../providers/favorites_provider.dart';
import '../services/pokemon_service.dart';
import '../widgets/pokemon_card.dart';
import 'pokemon_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _service = PokemonService();
  final Map<int, PokemonDetail> _details = {};
  final Map<int, PokemonListItem> _listItems = {};
  bool _isLoading = false;
  final Set<int> _loadedIds = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final favIds = context.watch<FavoritesProvider>().favoriteIds;
    final newIds = favIds.difference(_loadedIds);
    if (newIds.isNotEmpty) _fetchDetails(newIds);
  }

  Future<void> _fetchDetails(Set<int> ids) async {
    setState(() => _isLoading = true);
    for (final id in ids) {
      try {
        final detail = await _service.fetchPokemonDetail(id.toString());
        if (mounted) {
          setState(() {
            _details[id] = detail;
            _listItems[id] = PokemonListItem(
              name: detail.name,
              url: detail.url,
            );
            _loadedIds.add(id);
          });
        }
      } catch (_) {}
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final favIds = context.watch<FavoritesProvider>().favoriteIds;

    if (favIds.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.black26),
            SizedBox(height: 12),
            Text(
              'No favorites yet',
              style: TextStyle(fontSize: 16, color: Colors.black45),
            ),
            SizedBox(height: 4),
            Text(
              'Tap the heart on any Pokémon to add it here',
              style: TextStyle(fontSize: 13, color: Colors.black38),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final orderedIds = favIds.toList()..sort();

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          itemCount: orderedIds.length,
          itemBuilder: (context, index) {
            final id = orderedIds[index];
            final item = _listItems[id];
            if (item == null) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return PokemonCard(
              listItem: item,
              detail: _details[id],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PokemonDetailScreen(
                    listItem: item,
                    initialDetail: _details[id],
                  ),
                ),
              ),
            );
          },
        ),
        if (_isLoading)
          const Align(
            alignment: Alignment.topCenter,
            child: LinearProgressIndicator(color: Color(0xFFEF5350)),
          ),
      ],
    );
  }
}
