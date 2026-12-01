import 'package:flutter/material.dart';
import 'package:qalaim/core/storage/theme_mode_storage.dart';

class InMemoryThemeModeStorage implements ThemeModeStorage {
  InMemoryThemeModeStorage([this.mode = ThemeMode.system]);

  ThemeMode mode;

  @override
  ThemeMode read() => mode;

  @override
  Future<void> write(ThemeMode mode) async => this.mode = mode;
}
