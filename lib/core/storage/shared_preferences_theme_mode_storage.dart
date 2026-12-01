import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_mode_storage.dart';

class SharedPreferencesThemeModeStorage implements ThemeModeStorage {
  SharedPreferencesThemeModeStorage(this._preferences);

  static const _key = 'appearance.theme_mode';
  final SharedPreferences _preferences;

  @override
  ThemeMode read() {
    final value = _preferences.get(_key);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final saved = await _preferences.setString(_key, mode.name);
    if (!saved) throw StateError('Could not save the theme preference.');
  }
}
