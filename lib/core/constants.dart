import 'package:game_discovery_app/core/secrets.dart';

class ApiConfig {
  const ApiConfig._();

  static const baseUrl = 'https://api.rawg.io/api';
  static const apiKey = Secrets.rawgApiKey;
  static const pageSize = 20;
}

class GameGenre {
  const GameGenre(this.slug, this.label);

  final String slug;
  final String label;
}

const gameGenres = [
  GameGenre('action', 'Action'),
  GameGenre('adventure', 'Adventure'),
  GameGenre('role-playing-games-rpg', 'RPG'),
  GameGenre('puzzle', 'Puzzle'),
  GameGenre('indie', 'Indie'),
  GameGenre('strategy', 'Strategy'),
  GameGenre('simulation', 'Simulation'),
  GameGenre('shooter', 'Shooter'),
  GameGenre('platformer', 'Platformer'),
  GameGenre('racing', 'Racing'),
  GameGenre('casual', 'Casual'),
];
