import 'package:flutter/material.dart';

class PokemonCard extends StatelessWidget {
  final int index;
  final String name;
  final String url;
  final VoidCallback onTap;

  const PokemonCard({
    super.key,
    required this.index,
    required this.name,
    required this.url,
    required this.onTap,
  });

  String get _pokemonId {
    final parts = url.split('/').where((p) => p.isNotEmpty).toList();
    return parts.last;
  }

  String get _spriteUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$_pokemonId.png';

  @override
  Widget build(BuildContext context) {
    final displayName = name.isNotEmpty
        ? name[0].toUpperCase() + name.substring(1)
        : name;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: SizedBox(
          width: 48,
          height: 48,
          child: Image.network(
            _spriteUrl,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none, // mantém o estilo pixelado
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.catching_pokemon, size: 32),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            },
          ),
        ),
        title: Text(
          displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('#$_pokemonId'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}