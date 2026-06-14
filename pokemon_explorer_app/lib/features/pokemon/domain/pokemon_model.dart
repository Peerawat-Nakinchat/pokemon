class PokemonStats {
  final int hp;
  final int attack;
  final int defense;
  final int speed;

  PokemonStats({required this.hp, required this.attack, required this.defense, required this.speed});

  factory PokemonStats.fromJson(Map<String, dynamic> json) {
    return PokemonStats(
      hp: json['hp'] ?? 0,
      attack: json['attack'] ?? 0,
      defense: json['defense'] ?? 0,
      speed: json['speed'] ?? 0,
    );
  }
}

class PokemonModel {
  final int id;
  final String name;
  final List<String> types;
  final String imageUrl;
  final int? weight;
  final int? height;
  final PokemonStats? stats; // 📍 เพิ่ม Stats เข้ามา (เป็น null ได้เพราะหน้า List ไม่มีให้)

  PokemonModel({
    required this.id,
    required this.name,
    required this.types,
    required this.imageUrl,
    this.weight,
    this.height,
    this.stats,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    return PokemonModel(
      id: json['id'],
      name: json['name'],
      types: (json['types'] as List?)?.map((e) => e.toString()).toList() ?? [],
      imageUrl: json['imageUrl'],
      weight: json['weight'],
      height: json['height'],
      stats: json['stats'] != null ? PokemonStats.fromJson(json['stats']) : null,
    );
  }
}