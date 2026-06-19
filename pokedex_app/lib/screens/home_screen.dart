import 'package:flutter/material.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_list_item.dart';
import '../services/pokemon_service.dart';
import '../widgets/pokemon_card.dart';
import 'pokemon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = PokemonService();
  final _scrollController = ScrollController();
  final List<PokemonListItem> _items = [];
  final Map<int, PokemonDetail> _details = {};
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final newItems = await _service.fetchPokemonList(offset: _offset);
      if (newItems.isEmpty) {
        setState(() => _hasMore = false);
      } else {
        setState(() {
          _items.addAll(newItems);
          _offset += newItems.length;
        });
        _fetchDetailsForItems(newItems);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading Pokémon: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchDetailsForItems(List<PokemonListItem> items) async {
    for (final item in items) {
      try {
        final detail = await _service.fetchPokemonDetail(item.id.toString());
        if (mounted) {
          setState(() => _details[item.id] = detail);
        }
      } catch (_) {}
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _details.clear();
      _offset = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: const Color(0xFFEF5350),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: _items.length + (_isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFEF5350)),
              ),
            );
          }
          final item = _items[index];
          return PokemonCard(
            listItem: item,
            detail: _details[item.id],
            onTap: () => _openDetail(item),
          );
        },
      ),
    );
  }

  void _openDetail(PokemonListItem item) {
    final detail = _details[item.id];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PokemonDetailScreen(
          listItem: item,
          initialDetail: detail,
        ),
      ),
    );
  }
}
