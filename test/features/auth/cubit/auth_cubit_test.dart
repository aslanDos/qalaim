import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/features/auth/cubit/auth_cubit.dart';
import 'package:qalaim/features/auth/cubit/auth_state.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  test('Restores an existing session', () async {
    final repository = FakeAuthRepository()..user = FakeAuthRepository.testUser;
    final cubit = AuthCubit(repository: repository);
    await cubit.restoreSession();
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user, FakeAuthRepository.testUser);
    await cubit.close();
  });

  test(
    'An unavailable server offers retry instead of discarding a saved session',
    () async {
      final repository = FakeAuthRepository()
        ..failure = const AuthFailure('Offline');
      final cubit = AuthCubit(repository: repository);
      await cubit.restoreSession();
      expect(cubit.state.status, AuthStatus.unavailable);
      repository.failure = null;
      repository.user = FakeAuthRepository.testUser;
      await cubit.restoreSession();
      expect(cubit.state.status, AuthStatus.authenticated);
      await cubit.close();
    },
  );

  test('Blocks duplicate login and ignores results after disposal', () async {
    final pending = Completer<void>();
    final repository = FakeAuthRepository()..pending = pending.future;
    final cubit = AuthCubit(repository: repository);
    await cubit.restoreSession();
    final request = cubit.login(
      email: ' user@example.com ',
      password: 'password123',
    );
    await cubit.login(email: 'ignored@example.com', password: 'password123');
    expect(repository.loginCalls, 1);
    expect(repository.lastEmail, 'user@example.com');
    await cubit.close();
    pending.complete();
    await request;
    expect(cubit.isClosed, isTrue);
  });

  test('An expired session during password change returns to login', () async {
    final repository = FakeAuthRepository()..user = FakeAuthRepository.testUser;
    final cubit = AuthCubit(repository: repository);
    await cubit.restoreSession();
    repository.failure = const AuthFailure('Expired', code: 'SESSION_EXPIRED');
    await cubit.changePassword(
      currentPassword: 'old-password',
      newPassword: 'new-password',
    );
    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(cubit.state.user, isNull);
    await cubit.close();
  });
}
