import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:game_discovery_app/models/game_detail.dart';
import 'package:game_discovery_app/providers/backlog_provider.dart';
import 'package:game_discovery_app/providers/game_detail_provider.dart';
import 'package:game_discovery_app/services/game_api_service.dart';
import 'package:game_discovery_app/widgets/error_view.dart';
import 'package:game_discovery_app/widgets/game_image.dart';
import 'package:game_discovery_app/widgets/loading_view.dart';

class GameDetailsScreen extends ConsumerWidget {
  const GameDetailsScreen({super.key, required this.gameId, this.previewGame});

  final int gameId;
  final Game? previewGame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(gameDetailProvider(gameId));

    return Scaffold(
      appBar: AppBar(title: Text(previewGame?.name ?? 'Game details')),
      body: detail.when(
        loading: () => const LoadingView(),
        error: (error, stackTrace) => ErrorView(
          message: errorMessageOf(error),
          onRetry: () => ref.invalidate(gameDetailProvider(gameId)),
        ),
        data: (game) => _DetailsBody(game: game),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  const _DetailsBody({required this.game});

  final GameDetail game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final inBacklog = ref.watch(
      backlogProvider.select((games) => games.any((g) => g.id == game.id)),
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameImage(url: game.imageUrl, width: double.infinity, height: 240),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(game.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final genre in game.genres) Chip(label: Text(genre)),
                  ],
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.star_rounded,
                  label: 'Rating',
                  value: '${game.rating.toStringAsFixed(1)} / 5',
                ),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Released',
                  value: game.released ?? 'TBA',
                ),
                if (game.playtime > 0)
                  _InfoRow(
                    icon: Icons.timer_outlined,
                    label: 'Average playtime',
                    value: '${game.playtime} hours',
                  ),
                if (game.metacritic != null)
                  _InfoRow(
                    icon: Icons.verified_outlined,
                    label: 'Metacritic',
                    value: '${game.metacritic}',
                  ),
                if (game.platforms.isNotEmpty)
                  _InfoRow(
                    icon: Icons.devices_outlined,
                    label: 'Platforms',
                    value: game.platforms.join(', '),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(backlogProvider.notifier).toggle(game.toGame()),
                  icon: Icon(
                    inBacklog
                        ? Icons.bookmark_remove_outlined
                        : Icons.bookmark_add_outlined,
                  ),
                  label: Text(
                    inBacklog ? 'Remove from backlog' : 'Add to backlog',
                  ),
                ),
                const SizedBox(height: 24),
                Text('About', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  game.description.isEmpty
                      ? 'No description available.'
                      : game.description,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text('$label:', style: theme.textTheme.titleMedium),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
