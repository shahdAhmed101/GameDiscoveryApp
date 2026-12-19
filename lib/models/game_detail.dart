import 'package:game_discovery_app/models/game.dart';

class GameDetail {
  const GameDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.rating,
    required this.playtime,
    required this.genres,
    required this.platforms,
    this.imageUrl,
    this.released,
    this.metacritic,
  });

  final int id;
  final String name;
  final String description;
  final String? imageUrl;
  final double rating;
  final String? released;
  final int playtime;
  final int? metacritic;
  final List<String> genres;
  final List<String> platforms;

  factory GameDetail.fromJson(Map<String, dynamic> json) {
    return GameDetail(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown game',
      description: json['description_raw'] as String? ?? '',
      imageUrl: json['background_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      released: json['released'] as String?,
      playtime: json['playtime'] as int? ?? 0,
      metacritic: json['metacritic'] as int?,
      genres: (json['genres'] as List<dynamic>? ?? [])
          .map((genre) => (genre as Map<String, dynamic>)['name'] as String)
          .toList(),
      platforms: (json['platforms'] as List<dynamic>? ?? []).map((entry) {
        final platform =
            (entry as Map<String, dynamic>)['platform'] as Map<String, dynamic>;
        return platform['name'] as String;
      }).toList(),
    );
  }

  Game toGame() {
    return Game(
      id: id,
      name: name,
      imageUrl: imageUrl,
      rating: rating,
      released: released,
      genres: genres,
    );
  }
}
