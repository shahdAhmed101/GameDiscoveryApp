import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/providers/storage_providers.dart';

class Session {
  const Session({
    required this.onboarded,
    required this.username,
    required this.email,
  });

  final bool onboarded;
  final String username;
  final String email;
}

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() {
    final storage = ref.read(storageServiceProvider);
    return Session(
      onboarded: storage.onboarded,
      username: storage.username,
      email: storage.email,
    );
  }

  Future<void> completeOnboarding({
    required String username,
    required String email,
  }) async {
    await ref
        .read(storageServiceProvider)
        .saveProfile(username: username, email: email);
    state = Session(onboarded: true, username: username, email: email);
  }

  Future<void> signOut() async {
    await ref.read(storageServiceProvider).setOnboarded(false);
    state = Session(
      onboarded: false,
      username: state.username,
      email: state.email,
    );
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, Session>(SessionNotifier.new);
