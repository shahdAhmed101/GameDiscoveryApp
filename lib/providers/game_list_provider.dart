import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:game_discovery_app/providers/api_providers.dart';
import 'package:game_discovery_app/services/game_api_service.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

class SelectedGenreNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? slug) => state = slug;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final selectedGenreProvider =
    NotifierProvider<SelectedGenreNotifier, String?>(SelectedGenreNotifier.new);

class GameListState {
  const GameListState({
    required this.games,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Game> games;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  GameListState copyWith({
    List<Game>? games,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearError = false,
  }) {
    return GameListState(
      games: games ?? this.games,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }
}

class GameListNotifier extends AsyncNotifier<GameListState> {
  // Watching these makes the first page reload whenever they change.
  @override
  Future<GameListState> build() async {
    final query = ref.watch(searchQueryProvider);
    final genre = ref.watch(selectedGenreProvider);

    final result = await ref
        .read(gameApiServiceProvider)
        .fetchGames(page: 1, search: query, genre: genre);

    return GameListState(
      games: result.games,
      page: 1,
      hasMore: result.hasMore,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.loadMoreError != null) {
      return;
    }

    final query = ref.read(searchQueryProvider);
    final genre = ref.read(selectedGenreProvider);
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));

    try {
      final result = await ref
          .read(gameApiServiceProvider)
          .fetchGames(page: current.page + 1, search: query, genre: genre);
      if (_isStale(query, genre)) return;

      state = AsyncData(
        current.copyWith(
          games: [...current.games, ...result.games],
          page: current.page + 1,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      if (_isStale(query, genre)) return;
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: errorMessageOf(error),
        ),
      );
    }
  }

  Future<void> retryLoadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(clearError: true));
    await loadMore();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is shown by the UI through the provider state.
    }
  }

  // True if the search or genre changed while a request was in flight.
  bool _isStale(String query, String? genre) {
    return query != ref.read(searchQueryProvider) ||
        genre != ref.read(selectedGenreProvider);
  }
}

final gameListProvider = AsyncNotifierProvider<GameListNotifier, GameListState>(
    GameListNotifier.new);
