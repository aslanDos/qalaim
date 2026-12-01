import '../domain/auth_user.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final AuthUser user;

  factory AuthSession.fromResponse(Map<String, dynamic> json) {
    if (json['token_type'] != 'Bearer' ||
        json['expires_in'] is! int ||
        (json['expires_in'] as int) <= 0) {
      throw const FormatException('Invalid authentication response.');
    }
    return AuthSession(
      accessToken: _string(json, 'access_token'),
      refreshToken: _string(json, 'refresh_token'),
      expiresAt: DateTime.now().toUtc().add(
        Duration(seconds: json['expires_in'] as int),
      ),
      user: parseUser(json['user']),
    );
  }

  factory AuthSession.fromStorage(Map<String, dynamic> json) => AuthSession(
    accessToken: _string(json, 'access_token'),
    refreshToken: _string(json, 'refresh_token'),
    expiresAt: DateTime.parse(_string(json, 'expires_at')),
    user: parseUser(json['user']),
  );

  Map<String, dynamic> toStorage() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toUtc().toIso8601String(),
    'user': {'id': user.id, 'email': user.email},
  };

  static AuthUser parseUser(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid user response.');
    }
    return AuthUser(id: _string(value, 'id'), email: _string(value, 'email'));
  }

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw const FormatException('Invalid session data.');
    }
    return value;
  }
}
