import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_list_item.dart';
import '../utils/type_colors.dart';
import '../widgets/type_badge.dart';

class PokemonCard extends StatelessWidget {
  final PokemonListItem listItem;
  final PokemonDetail? detail;
  final VoidCallback onTap;

  const PokemonCard({
    super.key,
    required this.listItem,
    required this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final types = detail?.types ?? [];
    final primaryType = types.isNotEmpty ? types.first.name : 'normal';
    final gradient = TypeColors.cardGradient(primaryType);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildInfo()),
              const SizedBox(width: 8),
              _buildImage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    final types = detail?.types ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _capitalize(listItem.name),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            Text(
              listItem.formattedId,
              style: const TextStyle(fontSize: 14, color: Colors.black38),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          listItem.url,
          style: const TextStyle(fontSize: 11, color: Colors.black45),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        if (types.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: types.map((t) => TypeBadge(type: t.name)).toList(),
          )
        else
          const SizedBox(
            height: 28,
            child: Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImage() {
    return SizedBox(
      width: 90,
      height: 90,
      child: CachedNetworkImage(
        imageUrl: listItem.spriteUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) => const Icon(
          Icons.catching_pokemon,
          size: 60,
          color: Colors.black12,
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
