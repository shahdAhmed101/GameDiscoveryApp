import 'package:game_discovery_app/models/game.dart';

class GamePage {
  const GamePage({required this.games, required this.hasMore});

  final List<Game> games;
  final bool hasMore;

  factory GamePage.fromJson(Map<String, dynamic> json) {
    return GamePage(
      games: (json['results'] as List<dynamic>)
          .map((item) => Game.fromJson(item as Map<String, dynamic>))
          .toList(),
      hasMore: json['next'] != null,
    );
  }
}
