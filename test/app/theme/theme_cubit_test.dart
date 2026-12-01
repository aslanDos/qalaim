import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/app/theme/theme_cubit.dart';
import 'package:qalaim/core/storage/theme_mode_storage.dart';

import '../../helpers/in_memory_theme_mode_storage.dart';

void main() {
  test('Uses system on first launch and restores a saved selection', () async {
    final storage = InMemoryThemeModeStorage();
    final first = ThemeCubit(storage: storage);
    expect(first.state, ThemeMode.system);
    await first.setThemeMode(ThemeMode.dark);
    await first.close();

    final restored = ThemeCubit(storage: storage);
    expect(restored.state, ThemeMode.dark);
    await restored.setThemeMode(ThemeMode.system);
    await restored.close();
    expect(storage.mode, ThemeMode.system);
  });

  test('Serializes rapid selections and persists the final choice', () async {
    final storage = _ControlledStorage();
    final cubit = ThemeCubit(storage: storage);
    final dark = cubit.setThemeMode(ThemeMode.dark);
    final light = cubit.setThemeMode(ThemeMode.light);
    await Future<void>.delayed(Duration.zero);
    expect(storage.calls, [ThemeMode.dark]);
    storage.firstWrite.complete();
    await Future.wait([dark, light]);
    expect(storage.calls, [ThemeMode.dark, ThemeMode.light]);
    expect(cubit.state, ThemeMode.light);
    expect(storage.mode, ThemeMode.light);
    await cubit.close();
  });

  test(
    'A failed save keeps current mode and does not block the next save',
    () async {
      final storage = _ControlledStorage()..failNext = true;
      storage.firstWrite.complete();
      final cubit = ThemeCubit(storage: storage);
      await expectLater(cubit.setThemeMode(ThemeMode.dark), throwsStateError);
      expect(cubit.state, ThemeMode.system);
      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state, ThemeMode.light);
      await cubit.close();
    },
  );

  test('Closing during a save prevents late state emissions', () async {
    final storage = _ControlledStorage();
    final cubit = ThemeCubit(storage: storage);
    final change = cubit.setThemeMode(ThemeMode.dark);
    await Future<void>.delayed(Duration.zero);
    final close = cubit.close();
    storage.firstWrite.complete();
    await Future.wait([change, close]);
    expect(cubit.isClosed, isTrue);
    expect(cubit.state, ThemeMode.system);
  });
}

class _ControlledStorage extends InMemoryThemeModeStorage
    implements ThemeModeStorage {
  final firstWrite = Completer<void>();
  final calls = <ThemeMode>[];
  bool failNext = false;

  @override
  Future<void> write(ThemeMode mode) async {
    calls.add(mode);
    if (calls.length == 1) await firstWrite.future;
    if (failNext) {
      failNext = false;
      throw StateError('Test write failure');
    }
    await super.write(mode);
  }
}
