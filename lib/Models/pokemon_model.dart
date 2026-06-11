// lib/models/pokemon_model.dart

class PokemonModel {
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final List<String> abilities;
  final int baseExperience;
  final String spriteUrl;
  final Map<String, int> stats;

  PokemonModel({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.abilities,
    required this.baseExperience,
    required this.spriteUrl,
    required this.stats,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    final List<String> types = (json['types'] as List)
        .map((t) => t['type']['name'] as String)
        .toList();

    final List<String> abilities = (json['abilities'] as List)
        .map((a) => a['ability']['name'] as String)
        .toList();

    final Map<String, int> stats = {};
    for (final s in (json['stats'] as List)) {
      stats[s['stat']['name'] as String] = s['base_stat'] as int;
    }

    final sprites = json['sprites'] as Map<String, dynamic>;
    final spriteUrl = sprites['front_default'] as String? ?? '';

    return PokemonModel(
      id: json['id'] as int,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: types,
      abilities: abilities,
      baseExperience: json['base_experience'] as int? ?? 0,
      spriteUrl: spriteUrl,
      stats: stats,
    );
  }

  String get formattedName =>
      name[0].toUpperCase() + name.substring(1).replaceAll('-', ' ');

  String get formattedHeight => '${(height / 10).toStringAsFixed(1)} m';

  String get formattedWeight => '${(weight / 10).toStringAsFixed(1)} kg';
}