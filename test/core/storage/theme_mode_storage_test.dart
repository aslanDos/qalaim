import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/core/storage/shared_preferences_theme_mode_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Restores every mode through a new storage instance', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage = SharedPreferencesThemeModeStorage(preferences);
    expect(storage.read(), ThemeMode.system);
    for (final mode in ThemeMode.values) {
      await storage.write(mode);
      await preferences.reload();
      expect(SharedPreferencesThemeModeStorage(preferences).read(), mode);
    }
  });

  test(
    'Falls back to system for unknown or invalid persisted values',
    () async {
      SharedPreferences.setMockInitialValues({
        'appearance.theme_mode': 'sepia',
      });
      final preferences = await SharedPreferences.getInstance();
      final storage = SharedPreferencesThemeModeStorage(preferences);
      expect(storage.read(), ThemeMode.system);
      await preferences.setInt('appearance.theme_mode', 123);
      expect(storage.read(), ThemeMode.system);
    },
  );
}
