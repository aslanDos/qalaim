import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/shared_preferences_theme_mode_storage.dart';
import 'app.dart';

/// Restore appearance preferences before rendering the first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    QalaimApp(themeStorage: SharedPreferencesThemeModeStorage(preferences)),
  );
}
