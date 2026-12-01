import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/theme_mode_storage.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required ThemeModeStorage storage})
    : _storage = storage,
      super(storage.read());

  final ThemeModeStorage _storage;
  Future<void> _pendingWrite = Future<void>.value();

  /// Serialize changes so an earlier write cannot overwrite a later choice.
  /// A failed write keeps the current mode and propagates to the caller.
  Future<void> setThemeMode(ThemeMode mode) {
    final operation = _pendingWrite.then((_) async {
      if (isClosed || mode == state) return;
      await _storage.write(mode);
      if (!isClosed) emit(mode);
    });
    _pendingWrite = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  @override
  Future<void> close() async {
    await super.close();
    await _pendingWrite;
  }
}
