import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:game_discovery_app/models/game.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardedKey = 'onboarded';
  static const _usernameKey = 'username';
  static const _emailKey = 'email';
  static const _themeKey = 'theme_mode';
  static const _backlogKey = 'backlog';

  bool get onboarded => _prefs.getBool(_onboardedKey) ?? false;
  String get username => _prefs.getString(_usernameKey) ?? '';
  String get email => _prefs.getString(_emailKey) ?? '';

  Future<void> saveProfile({
    required String username,
    required String email,
  }) async {
    await _prefs.setString(_usernameKey, username);
    await _prefs.setString(_emailKey, email);
    await _prefs.setBool(_onboardedKey, true);
  }

  Future<void> setOnboarded(bool value) => _prefs.setBool(_onboardedKey, value);

  ThemeMode get themeMode {
    final name = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  List<Game> get backlog {
    final raw = _prefs.getStringList(_backlogKey) ?? [];
    return raw
        .map((item) => Game.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBacklog(List<Game> games) => _prefs.setStringList(
        _backlogKey,
        games.map((game) => jsonEncode(game.toJson())).toList(),
      );
}
