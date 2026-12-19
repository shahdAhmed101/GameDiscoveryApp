import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/providers/backlog_provider.dart';
import 'package:game_discovery_app/providers/game_list_provider.dart';
import 'package:game_discovery_app/providers/session_provider.dart';
import 'package:game_discovery_app/providers/theme_provider.dart';
import 'package:game_discovery_app/services/game_api_service.dart';
import 'package:game_discovery_app/widgets/empty_view.dart';
import 'package:game_discovery_app/widgets/error_view.dart';
import 'package:game_discovery_app/widgets/game_grid.dart';
import 'package:game_discovery_app/widgets/genre_chips.dart';
import 'package:game_discovery_app/widgets/loading_view.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(gameListProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchQueryProvider.notifier).set(value.trim());
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    ref.read(searchQueryProvider.notifier).set(value.trim());
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).set('');
    setState(() {});
  }

  Future<void> _confirmSignOut() async {
    final session = ref.read(sessionProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: Text(
            'You are signed in as ${session.username} (${session.email}).'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(sessionProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(gameListProvider);
    final session = ref.watch(sessionProvider);
    final backlogCount =
        ref.watch(backlogProvider.select((list) => list.length));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', height: 28),
            const SizedBox(width: 8),
            const Flexible(
              child: Text('Game Discovery', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
          IconButton(
            tooltip: 'My backlog',
            icon: Badge.count(
              count: backlogCount,
              isLabelVisible: backlogCount > 0,
              child: const Icon(Icons.bookmarks_outlined),
            ),
            onPressed: () => context.push('/backlog'),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Hi, ${session.username}! What are we playing next?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: 'Search games',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          const GenreChips(),
          Expanded(
            child: games.when(
              loading: () => const LoadingView(),
              error: (error, stackTrace) => ErrorView(
                message: errorMessageOf(error),
                onRetry: () => ref.invalidate(gameListProvider),
              ),
              data: (state) {
                if (state.games.isEmpty) {
                  return const EmptyView(
                    title: 'No games found',
                    message: 'Try a different search or genre.',
                  );
                }
                return GameGrid(state: state, controller: _scrollController);
              },
            ),
          ),
        ],
      ),
    );
  }
}
