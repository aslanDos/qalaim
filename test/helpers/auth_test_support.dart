import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:qalaim/features/auth/data/auth_session.dart';
import 'package:qalaim/features/auth/data/auth_session_storage.dart';

class MemoryAuthSessionStorage implements AuthSessionStorage {
  AuthSession? session;
  bool failWrite = false;

  @override
  Future<AuthSession?> read() async => session;
  @override
  Future<void> write(AuthSession value) async {
    if (failWrite) throw StateError('Storage unavailable');
    session = value;
  }

  @override
  Future<void> clear() async => session = null;
}

Map<String, dynamic> userJson() => {
  'id': '01950000-0000-7000-8000-000000000000',
  'email': 'user@example.com',
  'created_at': '2026-12-01T00:00:00Z',
  'updated_at': '2026-12-01T00:00:00Z',
};

Map<String, dynamic> sessionJson({
  String token = 'access',
  int expiresIn = 900,
}) => {
  'access_token': token,
  'refresh_token': 'refresh-$token',
  'token_type': 'Bearer',
  'expires_in': expiresIn,
  'user': userJson(),
};

class StubApiAdapter implements HttpClientAdapter {
  StubApiAdapter(this.handler);
  final Future<(int, Object?)> Function(RequestOptions) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, data) = await handler(options);
    return ResponseBody.fromString(
      data == null ? '' : jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [
          status >= 400 ? 'application/problem+json' : 'application/json',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
