import 'package:flutter/material.dart';

abstract interface class ThemeModeStorage {
  ThemeMode read();
  Future<void> write(ThemeMode mode);
}
