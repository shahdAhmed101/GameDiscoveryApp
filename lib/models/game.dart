class Game {
  const Game({
    required this.id,
    required this.name,
    required this.rating,
    required this.genres,
    this.imageUrl,
    this.released,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final double rating;
  final String? released;
  final List<String> genres;

  String? get releaseYear {
    final date = released;
    if (date == null || date.length < 4) return null;
    return date.substring(0, 4);
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown game',
      imageUrl: json['background_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      released: json['released'] as String?,
      genres: (json['genres'] as List<dynamic>? ?? [])
          .map((genre) => (genre as Map<String, dynamic>)['name'] as String)
          .toList(),
    );
  }

  // Written in the same shape the API uses, so fromJson can read it back
  // when the backlog is loaded from shared_preferences.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'background_image': imageUrl,
      'rating': rating,
      'released': released,
      'genres': genres.map((name) => {'name': name}).toList(),
    };
  }
}
