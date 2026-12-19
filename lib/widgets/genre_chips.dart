import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/core/constants.dart';
import 'package:game_discovery_app/providers/game_list_provider.dart';

class GenreChips extends ConsumerWidget {
  const GenreChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedGenreProvider);

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: gameGenres.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final GameGenre? genre = index == 0 ? null : gameGenres[index - 1];

          return ChoiceChip(
            label: Text(genre?.label ?? 'All'),
            selected: selected == genre?.slug,
            onSelected: (_) =>
                ref.read(selectedGenreProvider.notifier).select(genre?.slug),
          );
        },
      ),
    );
  }
}
