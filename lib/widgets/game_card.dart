import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:game_discovery_app/providers/backlog_provider.dart';
import 'package:game_discovery_app/widgets/game_image.dart';

// Needs a bounded height (the grid and the backlog list both give it 136).
class GameCard extends ConsumerWidget {
  const GameCard({super.key, required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final inBacklog = ref.watch(
      backlogProvider.select((games) => games.any((g) => g.id == game.id)),
    );
    final year = game.releaseYear;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 110, child: GameImage(url: game.imageUrl)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      game.genres.isEmpty
                          ? 'No genre listed'
                          : game.genres.take(2).join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          game.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall,
                        ),
                        if (year != null) ...[
                          const SizedBox(width: 12),
                          Text(year, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: inBacklog ? 'Remove from backlog' : 'Add to backlog',
              icon: Icon(
                inBacklog
                    ? Icons.bookmark_added_rounded
                    : Icons.bookmark_add_outlined,
              ),
              onPressed: () => ref.read(backlogProvider.notifier).toggle(game),
            ),
          ],
        ),
      ),
    );
  }
}
