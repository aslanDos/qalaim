import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/core/network/api_client.dart';
import 'package:qalaim/features/auth/data/api_auth_repository.dart';
import 'package:qalaim/features/auth/data/auth_session.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';

import '../../../helpers/auth_test_support.dart';

void main() {
  test(
    'Local backend authentication lifecycle',
    () async {
      final client = createApiClient(Uri.parse('http://localhost:8080'));
      final storage = MemoryAuthSessionStorage();
      final repository = ApiAuthRepository(client: client, storage: storage);
      final email =
          'flutter-smoke-${DateTime.now().microsecondsSinceEpoch}@example.test';
      final random = Random.secure();
      final password = base64UrlEncode(
        List.generate(24, (_) => random.nextInt(256)),
      );
      final newPassword = base64UrlEncode(
        List.generate(24, (_) => random.nextInt(256)),
      );
      try {
        final registered = await repository.register(
          email: email,
          password: password,
        );
        expect(registered.email == email, isTrue);
        await repository.logout();
        await repository.login(email: email, password: password);
        final restored = ApiAuthRepository(client: client, storage: storage);
        expect((await restored.restoreSession())?.id == registered.id, isTrue);
        final session = storage.session!;
        storage.session = AuthSession(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          expiresAt: DateTime.utc(2000),
          user: session.user,
        );
        final refreshed = ApiAuthRepository(client: client, storage: storage);
        expect((await refreshed.restoreSession())?.id == registered.id, isTrue);
        expect(storage.session!.refreshToken != session.refreshToken, isTrue);
        await expectLater(
          refreshed.changePassword(
            currentPassword: 'incorrect-password',
            newPassword: newPassword,
          ),
          throwsA(
            isA<AuthFailure>().having(
              (error) => error.code,
              'code',
              'UNAUTHORIZED',
            ),
          ),
        );
        await refreshed.changePassword(
          currentPassword: password,
          newPassword: newPassword,
        );
        expect(await refreshed.restoreSession(), isNull);
        await refreshed.login(email: email, password: newPassword);
        await refreshed.logout();
        expect(await refreshed.restoreSession(), isNull);
      } finally {
        client.close(force: true);
      }
    },
    skip: !const bool.fromEnvironment('RUN_LOCAL_AUTH_SMOKE'),
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
