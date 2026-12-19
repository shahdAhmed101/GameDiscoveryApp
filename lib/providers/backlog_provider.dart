import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:game_discovery_app/providers/storage_providers.dart';

class BacklogNotifier extends Notifier<List<Game>> {
  @override
  List<Game> build() => ref.read(storageServiceProvider).backlog;

  Future<void> toggle(Game game) async {
    final exists = state.any((item) => item.id == game.id);
    state = exists
        ? state.where((item) => item.id != game.id).toList()
        : [game, ...state];
    await ref.read(storageServiceProvider).saveBacklog(state);
  }
}

final backlogProvider =
    NotifierProvider<BacklogNotifier, List<Game>>(BacklogNotifier.new);
