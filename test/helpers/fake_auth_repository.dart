import 'package:qalaim/features/auth/domain/auth_repository.dart';
import 'package:qalaim/features/auth/domain/auth_user.dart';

class FakeAuthRepository implements AuthRepository {
  AuthUser? user;
  Exception? failure;
  int loginCalls = 0;
  int registerCalls = 0;
  String? lastEmail;
  Future<void>? pending;
  static const testUser = AuthUser(id: 'test-user', email: 'user@example.com');

  void _check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    _check();
    return user;
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    lastEmail = email;
    if (pending != null) await pending;
    _check();
    return user = testUser;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    registerCalls++;
    lastEmail = email;
    _check();
    return user = testUser;
  }

  @override
  Future<AuthUser> currentUser() async {
    _check();
    return user!;
  }

  @override
  Future<void> logout() async {
    _check();
    user = null;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _check();
    user = null;
  }
}
