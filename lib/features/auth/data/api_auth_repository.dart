import 'package:dio/dio.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_session.dart';
import 'auth_session_storage.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this._client, required this._storage});

  final Dio _client;
  final AuthSessionStorage _storage;
  AuthSession? _session;
  Future<AuthSession>? _refreshing;

  @override
  Future<AuthUser?> restoreSession() async {
    _session ??= await _storage.read();
    if (_session == null) return null;
    try {
      return await currentUser();
    } on AuthFailure catch (error) {
      if (error.code == 'SESSION_EXPIRED') return null;
      rethrow;
    }
  }

  @override
  Future<AuthUser> login({required String email, required String password}) =>
      _authenticate('/api/v1/auth/login', email, password);

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) => _authenticate('/api/v1/auth/register', email, password);

  Future<AuthUser> _authenticate(
    String path,
    String email,
    String password,
  ) async {
    final data = await _request(
      'POST',
      path,
      data: {'email': email.trim(), 'password': password},
    );
    final session = _parseSession(data);
    await _save(session);
    return session.user;
  }

  @override
  Future<AuthUser> currentUser() async {
    try {
      final data = await _authorized('GET', '/api/v1/users/me');
      return AuthSession.parseUser(data);
    } on FormatException {
      throw const AuthFailure('Сервер вернул некорректные данные.');
    } on AuthFailure catch (error) {
      if (error.statusCode == 404) await _expire();
      rethrow;
    }
  }

  Future<Object?> _authorized(
    String method,
    String path, {
    Object? data,
  }) async {
    var session = _session;
    if (session == null) await _expire();
    session = _session!;
    if (!session.expiresAt.isAfter(
      DateTime.now().toUtc().add(const Duration(seconds: 30)),
    )) {
      session = await _refresh();
    }
    try {
      return await _request(
        method,
        path,
        data: data,
        accessToken: session.accessToken,
      );
    } on AuthFailure catch (error) {
      if (error.statusCode != 401) rethrow;
      // Another authorized request may already have rotated this access token.
      final latest = _session;
      final renewed =
          latest != null && latest.accessToken != session.accessToken
          ? latest
          : await _refresh();
      try {
        return await _request(
          method,
          path,
          data: data,
          accessToken: renewed.accessToken,
        );
      } on AuthFailure catch (retryError) {
        if (retryError.statusCode == 401 &&
            !path.endsWith('/change-password')) {
          await _expire();
        }
        rethrow;
      }
    }
  }

  Future<AuthSession> _refresh() async {
    final pending = _refreshing;
    if (pending != null) return pending;
    final operation = _rotate();
    _refreshing = operation;
    try {
      return await operation;
    } finally {
      _refreshing = null;
    }
  }

  Future<AuthSession> _rotate() async {
    final session = _session;
    if (session == null) await _expire();
    try {
      final data = await _request(
        'POST',
        '/api/v1/auth/refresh',
        data: {'refresh_token': session.refreshToken},
      );
      final renewed = _parseSession(data);
      // Persist the rotated pair together before exposing it to any caller.
      await _save(renewed);
      return renewed;
    } on AuthFailure catch (error) {
      if (error.statusCode == 401 || error.statusCode == 400) await _expire();
      rethrow;
    }
  }

  Future<void> _save(AuthSession session) async {
    try {
      await _storage.write(session);
      _session = session;
    } catch (error) {
      // Never continue using an old refresh token after successful rotation.
      _session = null;
      try {
        await _storage.clear();
      } catch (_) {
        /* Report the original save failure. */
      }
      if (error is AuthFailure) rethrow;
      throw const AuthFailure(
        'Не удалось сохранить сессию в защищённом хранилище. Войдите снова.',
      );
    }
  }

  Future<Never> _expire() async {
    await _storage.clear();
    _session = null;
    throw const AuthFailure(
      'Сессия истекла. Войдите снова.',
      code: 'SESSION_EXPIRED',
      statusCode: 401,
    );
  }

  @override
  Future<void> logout() async {
    // Let a pending rotation finish so the server revokes the latest token.
    final pending = _refreshing;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {
        /* Local logout is still available. */
      }
    }
    final session = _session;
    // Clear locally first. A failed remote revocation must not retain a session.
    await _storage.clear();
    _session = null;
    if (session != null) {
      try {
        await _request(
          'POST',
          '/api/v1/auth/logout',
          data: {'refresh_token': session.refreshToken},
        );
      } on AuthFailure {
        // Remote revocation is best effort when the device is offline.
      }
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // A 401 here can mean an incorrect current password, not an expired access token.
    await _authorized(
      'POST',
      '/api/v1/auth/change-password',
      data: {'current_password': currentPassword, 'new_password': newPassword},
    );
    await _storage.clear();
    _session = null;
  }

  AuthSession _parseSession(Object? data) {
    try {
      if (data is! Map<String, dynamic>) throw const FormatException();
      return AuthSession.fromResponse(data);
    } on FormatException {
      throw const AuthFailure('Сервер вернул некорректные данные авторизации.');
    }
  }

  Future<Object?> _request(
    String method,
    String path, {
    Object? data,
    String? accessToken,
  }) async {
    try {
      final response = await _client.request<Object?>(
        path,
        data: data,
        options: Options(
          method: method,
          headers: accessToken == null
              ? null
              : {'Authorization': 'Bearer $accessToken'},
        ),
      );
      return response.data;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final problem = error.response?.data;
      final rawCode = problem is Map ? problem['code'] : null;
      final rawDetail = problem is Map ? problem['detail'] : null;
      final code = rawCode is String ? rawCode : null;
      final detail = rawDetail is String ? rawDetail : null;
      final message = switch (status) {
        401 =>
          path.endsWith('/change-password')
              ? 'Текущий пароль неверный.'
              : 'Неверный email или пароль.',
        409 => 'Аккаунт с таким email уже существует.',
        422 => 'Проверьте данные. Пароль должен содержать от 8 до 72 байт.',
        429 => 'Слишком много попыток. Попробуйте позже.',
        null => 'Не удалось подключиться к серверу. Проверьте соединение и повторите попытку.',
        >= 500 => 'Сервис временно недоступен. Попробуйте позже.',
        _ =>
          detail?.isNotEmpty == true ? detail! : 'Не удалось выполнить запрос.',
      };
      throw AuthFailure(message, statusCode: status, code: code);
    } on FormatException {
      throw const AuthFailure('Сервер вернул некорректный ответ.');
    }
  }
}
