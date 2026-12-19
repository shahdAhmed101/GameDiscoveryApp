import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Overridden in main() with the real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.watch(sharedPreferencesProvider)),
);
