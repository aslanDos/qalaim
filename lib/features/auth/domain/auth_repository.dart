import 'auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> restoreSession();
  Future<AuthUser> login({required String email, required String password});
  Future<AuthUser> register({required String email, required String password});
  Future<AuthUser> currentUser();
  Future<void> logout();
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
