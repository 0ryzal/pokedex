import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_list_item.dart';
import '../providers/favorites_provider.dart';
import '../services/pokemon_service.dart';
import '../utils/type_colors.dart';
import '../widgets/type_badge.dart';

class PokemonDetailScreen extends StatefulWidget {
  final PokemonListItem listItem;
  final PokemonDetail? initialDetail;

  const PokemonDetailScreen({
    super.key,
    required this.listItem,
    this.initialDetail,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  PokemonDetail? _detail;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _detail = widget.initialDetail;
    if (_detail == null) _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final detail = await PokemonService().fetchPokemonDetail(
        widget.listItem.id.toString(),
      );
      if (mounted) setState(() => _detail = detail);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load detail: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final primaryType =
        detail?.types.isNotEmpty == true ? detail!.types.first.name : 'normal';
    final bgColor = TypeColors.of(primaryType).withAlpha(50);

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(detail, primaryType),
          SliverToBoxAdapter(
            child: _isLoading && detail == null
                ? const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : detail != null
                ? _buildBody(detail)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(PokemonDetail? detail, String primaryType) {
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(widget.listItem.id);

    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: TypeColors.of(primaryType),
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
          color: Colors.white,
          onPressed: () => favorites.toggle(widget.listItem.id),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          _capitalize(widget.listItem.name),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TypeColors.of(primaryType),
                    TypeColors.of(primaryType).withAlpha(180),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 60,
              child: Hero(
                tag: 'pokemon_${widget.listItem.id}',
                child: CachedNetworkImage(
                  imageUrl: widget.listItem.spriteUrl,
                  height: 160,
                  width: 160,
                  fit: BoxFit.contain,
                  placeholder: (context, url) =>
                      const CircularProgressIndicator(color: Colors.white),
                  errorWidget: (context, url, error) => const Icon(
                    Icons.catching_pokemon,
                    size: 100,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(PokemonDetail detail) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Detail URL'),
          const SizedBox(height: 4),
          SelectableText(
            detail.url,
            style: const TextStyle(fontSize: 13, color: Colors.blue),
          ),
          const SizedBox(height: 16),
          _sectionHeader('Types'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: detail.types.map((t) => TypeBadge(type: t.name)).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _infoChip(Icons.height, '${detail.heightInMeters} m', 'Height'),
              const SizedBox(width: 12),
              _infoChip(
                Icons.monitor_weight_outlined,
                '${detail.weightInKg} kg',
                'Weight',
              ),
              const SizedBox(width: 12),
              _infoChip(Icons.star_outline, '${detail.baseExperience}', 'Base XP'),
            ],
          ),
          const SizedBox(height: 20),
          _sectionHeader('Base Stats'),
          const SizedBox(height: 12),
          ...detail.stats.map((s) => _statRow(s)),
          const SizedBox(height: 20),
          _sectionHeader('Abilities'),
          const SizedBox(height: 8),
          ...detail.abilities.map(
            (a) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 8, color: Colors.grey[400]),
                  const SizedBox(width: 8),
                  Text(
                    _capitalize(a.name.replaceAll('-', ' ')),
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (a.isHidden) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Hidden',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
  );

  Widget _infoChip(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(PokemonStat stat) {
    final maxStat = 255.0;
    final percentage = (stat.baseStat / maxStat).clamp(0.0, 1.0);
    final label = _statLabel(stat.name);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '${stat.baseStat}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _statColor(percentage),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statColor(double pct) {
    if (pct < 0.33) return const Color(0xFFF08030);
    if (pct < 0.66) return const Color(0xFFF8D030);
    return const Color(0xFF78C850);
  }

  String _statLabel(String name) {
    const map = {
      'hp': 'HP',
      'attack': 'ATK',
      'defense': 'DEF',
      'special-attack': 'Sp.ATK',
      'special-defense': 'Sp.DEF',
      'speed': 'SPD',
    };
    return map[name] ?? name;
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
