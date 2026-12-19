import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game_detail.dart';
import 'package:game_discovery_app/providers/api_providers.dart';

final gameDetailProvider =
    FutureProvider.autoDispose.family<GameDetail, int>((ref, id) {
  return ref.watch(gameApiServiceProvider).fetchGameDetail(id);
});
