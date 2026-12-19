import 'package:flutter_test/flutter_test.dart';
import 'package:game_discovery_app/models/game.dart';

void main() {
  final json = {
    'id': 1,
    'name': 'Portal 2',
    'background_image': null,
    'rating': 4.6,
    'released': '2011-04-18',
    'genres': [
      {'name': 'Puzzle'},
    ],
  };

  test('Game.fromJson parses the fields the app uses', () {
    final game = Game.fromJson(json);

    expect(game.name, 'Portal 2');
    expect(game.releaseYear, '2011');
    expect(game.genres, ['Puzzle']);
  });

  test('toJson output can be read back by fromJson', () {
    final game = Game.fromJson(Game.fromJson(json).toJson());

    expect(game.id, 1);
    expect(game.genres, ['Puzzle']);
  });
}
