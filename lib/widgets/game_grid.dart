import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/providers/game_list_provider.dart';
import 'package:game_discovery_app/widgets/game_card.dart';
import 'package:go_router/go_router.dart';

class GameGrid extends ConsumerWidget {
  const GameGrid({super.key, required this.state, required this.controller});

  final GameListState state;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameListProvider.notifier);
    final showFooter = state.isLoadingMore || state.loadMoreError != null;

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: GridView.builder(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 480,
          mainAxisExtent: 136,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: state.games.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.games.length) {
            final error = state.loadMoreError;
            if (error == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _LoadMoreError(
                message: error, onRetry: notifier.retryLoadMore);
          }

          final game = state.games[index];
          return GameCard(
            game: game,
            onTap: () => context.push('/game/${game.id}', extra: game),
          );
        },
      ),
    );
  }
}

class _LoadMoreError extends StatelessWidget {
  const _LoadMoreError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(message, textAlign: TextAlign.center),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}
