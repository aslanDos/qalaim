import '../domain/auth_user.dart';

enum AuthStatus { restoring, unauthenticated, authenticated, unavailable }

class AuthState {
  const AuthState({
    this.status = AuthStatus.restoring,
    this.user,
    this.isSubmitting = false,
    this.error,
    this.notice,
  });

  final AuthStatus status;
  final AuthUser? user;
  final bool isSubmitting;
  final String? error;
  final String? notice;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool? isSubmitting,
    String? error,
    String? notice,
  }) => AuthState(
    status: status ?? this.status,
    user: user ?? this.user,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: error,
    notice: notice,
  );
  @override
  bool operator ==(Object other) =>
      other is AuthState &&
      status == other.status &&
      user == other.user &&
      isSubmitting == other.isSubmitting &&
      error == other.error &&
      notice == other.notice;

  @override
  int get hashCode => Object.hash(status, user, isSubmitting, error, notice);
}
