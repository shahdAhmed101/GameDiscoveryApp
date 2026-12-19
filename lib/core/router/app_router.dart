import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:game_discovery_app/providers/session_provider.dart';
import 'package:game_discovery_app/screens/backlog_screen.dart';
import 'package:game_discovery_app/screens/game_details_screen.dart';
import 'package:game_discovery_app/screens/home_screen.dart';
import 'package:game_discovery_app/screens/onboarding_screen.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Tells GoRouter to re-run `redirect` whenever the onboarding flag changes.
  final onboardedNotifier =
      ValueNotifier<bool>(ref.read(sessionProvider).onboarded);
  ref.listen<Session>(sessionProvider, (previous, next) {
    onboardedNotifier.value = next.onboarded;
  });
  ref.onDispose(onboardedNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: onboardedNotifier,
    redirect: (context, state) {
      final onboarded = ref.read(sessionProvider).onboarded;
      final atOnboarding = state.matchedLocation == '/onboarding';

      if (!onboarded && !atOnboarding) return '/onboarding';
      if (onboarded && atOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/backlog',
        builder: (context, state) => const BacklogScreen(),
      ),
      GoRoute(
        path: '/game/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return GameDetailsScreen(
            gameId: id,
            previewGame: state.extra as Game?,
          );
        },
      ),
    ],
  );
});
