import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/core/router/app_router.dart';
import 'package:game_discovery_app/core/theme/app_theme.dart';
import 'package:game_discovery_app/providers/theme_provider.dart';

class GameDiscoveryApp extends ConsumerWidget {
  const GameDiscoveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Game Discovery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
