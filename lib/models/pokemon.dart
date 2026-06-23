class Pokemon {
  final int id;
  final String name;
  final List<String> types;
  final Map<String, int> stats;
  final List<String> abilities;
  final List<String> moves;
  final String spriteUrl;
  final String artworkUrl;

  Pokemon({
    required this.id,
    required this.name,
    required this.types,
    required this.stats,
    required this.abilities,
    required this.moves,
    required this.spriteUrl,
    required this.artworkUrl,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      id: json['id'],
      name: json['name'],
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      stats: {
        for (var s in json['stats'])
          s['stat']['name']: s['base_stat'] as int
      },
      abilities: (json['abilities'] as List)
          .map((a) => a['ability']['name'] as String)
          .toList(),
      moves: (json['moves'] as List)
          .map((m) => m['move']['name'] as String)
          .toList(),
      spriteUrl: json['sprites']['front_default'] ?? '',
      artworkUrl: json['sprites']['other']?['official-artwork']
              ?['front_default'] ??
          json['sprites']['front_default'] ??
          '',
    );
  }
}