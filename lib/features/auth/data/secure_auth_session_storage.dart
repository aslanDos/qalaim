import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';

import '../domain/auth_failure.dart';

import 'auth_session.dart';
import 'auth_session_storage.dart';

class SecureAuthSessionStorage implements AuthSessionStorage {
  const SecureAuthSessionStorage({
    required this._storage,
    required this._serverOrigin,
  });

  final FlutterSecureStorage _storage;
  final String _serverOrigin;
  String get _key => 'auth.session.v1.${Uri.encodeComponent(_serverOrigin)}';

  @override
  Future<AuthSession?> read() => _withStorage(_read);

  Future<AuthSession?> _read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) throw const FormatException();
      return AuthSession.fromStorage(json);
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(AuthSession session) => _withStorage(
    () => _storage.write(key: _key, value: jsonEncode(session.toStorage())),
  );

  @override
  Future<void> clear() => _withStorage(() => _storage.delete(key: _key));

  Future<T> _withStorage<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on MissingPluginException {
      throw const AuthFailure(
        'Защищённое хранилище недоступно в этой версии приложения. Обновите приложение и попробуйте снова.',
        code: 'NATIVE_STORAGE_UNAVAILABLE',
      );
    } on PlatformException {
      // Do not expose platform messages: they may contain storage metadata.
      throw const AuthFailure(
        'Не удалось открыть защищённое хранилище. Повторите попытку после разблокировки устройства.',
        code: 'SECURE_STORAGE_UNAVAILABLE',
      );
    }
  }
}
