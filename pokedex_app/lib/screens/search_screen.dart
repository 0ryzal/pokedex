import 'package:flutter/material.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_list_item.dart';
import '../services/pokemon_service.dart';
import '../widgets/pokemon_card.dart';
import 'pokemon_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _service = PokemonService();
  PokemonDetail? _result;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _error = null;
    });

    try {
      final detail = await _service.fetchPokemonDetail(q);
      if (mounted) setState(() => _result = detail);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Pokémon "$q" not found. Try a name or number.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search by name or number...',
            border: InputBorder.none,
          ),
          onSubmitted: _search,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.black45),
              onPressed: () {
                _controller.clear();
                setState(() {
                  _result = null;
                  _error = null;
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFFEF5350)),
            onPressed: () => _search(_controller.text),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFEF5350)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 64, color: Colors.black26),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black45),
              ),
            ],
          ),
        ),
      );
    }
    if (_result != null) {
      final detail = _result!;
      final listItem = PokemonListItem(name: detail.name, url: detail.url);
      return ListView(
        padding: const EdgeInsets.only(top: 8),
        children: [
          PokemonCard(
            listItem: listItem,
            detail: detail,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PokemonDetailScreen(
                  listItem: listItem,
                  initialDetail: detail,
                ),
              ),
            ),
          ),
        ],
      );
    }
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.catching_pokemon, size: 64, color: Colors.black12),
          SizedBox(height: 12),
          Text(
            'Search for a Pokémon by\nname or Pokédex number',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black38),
          ),
        ],
      ),
    );
  }
}
