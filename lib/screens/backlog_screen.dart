import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/providers/backlog_provider.dart';
import 'package:game_discovery_app/widgets/empty_view.dart';
import 'package:game_discovery_app/widgets/game_card.dart';
import 'package:go_router/go_router.dart';

class BacklogScreen extends ConsumerWidget {
  const BacklogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(backlogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My backlog')),
      body: games.isEmpty
          ? const EmptyView(
              title: 'Your backlog is empty',
              message:
                  'Bookmark games from the home screen and they will show up here.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SizedBox(
                        height: 136,
                        child: GameCard(
                          game: game,
                          onTap: () =>
                              context.push('/game/${game.id}', extra: game),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
