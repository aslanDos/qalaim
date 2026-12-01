import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/core/network/api_client.dart';
import 'package:qalaim/features/auth/data/api_auth_repository.dart';
import 'package:qalaim/features/auth/data/auth_session.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';

import '../../../helpers/auth_test_support.dart';

void main() {
  late MemoryAuthSessionStorage storage;
  late Dio client;
  late ApiAuthRepository repository;

  setUp(() {
    storage = MemoryAuthSessionStorage();
    client = createApiClient(Uri.parse('http://localhost:8080'));
    repository = ApiAuthRepository(client: client, storage: storage);
  });
  tearDown(() => client.close(force: true));

  test(
    'Register and login send only contract fields and persist the session',
    () async {
      final paths = <String>[];
      client.httpClientAdapter = StubApiAdapter((request) async {
        paths.add(request.path);
        expect(request.data, {
          'email': 'user@example.com',
          'password': 'password123',
        });
        expect(request.headers.containsKey('Authorization'), isFalse);
        return (request.path.endsWith('register') ? 201 : 200, sessionJson());
      });
      await repository.register(
        email: ' user@example.com ',
        password: 'password123',
      );
      await repository.login(
        email: 'user@example.com',
        password: 'password123',
      );
      expect(paths, ['/api/v1/auth/register', '/api/v1/auth/login']);
      expect(storage.session?.refreshToken, 'refresh-access');
    },
  );

  test('Parallel restore requests rotate an expired token only once', () async {
    storage.session = AuthSession.fromResponse(sessionJson(expiresIn: 1));
    var rotations = 0;
    final entered = Completer<void>();
    final release = Completer<void>();
    client.httpClientAdapter = StubApiAdapter((request) async {
      if (request.path.endsWith('refresh')) {
        rotations++;
        entered.complete();
        await release.future;
        expect(request.data, {'refresh_token': 'refresh-access'});
        return (200, sessionJson(token: 'new-access'));
      }
      expect(request.headers['Authorization'], 'Bearer new-access');
      return (200, userJson());
    });
    final first = repository.restoreSession();
    await entered.future;
    final second = repository.restoreSession();
    release.complete();
    final users = await Future.wait([first, second]);
    expect(users.every((user) => user?.email == 'user@example.com'), isTrue);
    expect(rotations, 1);
    expect(storage.session?.refreshToken, 'refresh-new-access');
  });

  test('A 401 profile response refreshes and retries once', () async {
    storage.session = AuthSession.fromResponse(sessionJson());
    final calls = <String>[];
    client.httpClientAdapter = StubApiAdapter((request) async {
      calls.add(request.path);
      if (request.path.endsWith('refresh')) {
        return (200, sessionJson(token: 'renewed'));
      }
      return request.headers['Authorization'] == 'Bearer access'
          ? (401, {'code': 'UNAUTHORIZED', 'detail': 'Expired'})
          : (200, userJson());
    });
    expect((await repository.restoreSession())?.email, 'user@example.com');
    expect(calls, [
      '/api/v1/users/me',
      '/api/v1/auth/refresh',
      '/api/v1/users/me',
    ]);
  });

  test('Rejected refresh clears the persisted session', () async {
    storage.session = AuthSession.fromResponse(sessionJson(expiresIn: 1));
    client.httpClientAdapter = StubApiAdapter(
      (_) async => (401, {'code': 'UNAUTHORIZED'}),
    );
    expect(await repository.restoreSession(), isNull);
    expect(storage.session, isNull);
  });

  test(
    'Transient server failures retain the saved session for retry',
    () async {
      storage.session = AuthSession.fromResponse(sessionJson(expiresIn: 1));
      client.httpClientAdapter = StubApiAdapter(
        (_) async => (503, {'code': 'SERVICE_UNAVAILABLE'}),
      );
      await expectLater(
        repository.restoreSession(),
        throwsA(isA<AuthFailure>()),
      );
      expect(storage.session, isNotNull);
    },
  );

  test('Wrong current password does not sign out a valid user', () async {
    storage.session = AuthSession.fromResponse(sessionJson());
    client.httpClientAdapter = StubApiAdapter((request) async {
      if (request.path.endsWith('/me')) return (200, userJson());
      if (request.path.endsWith('refresh')) {
        return (200, sessionJson(token: 'renewed'));
      }
      return (
        401,
        {'code': 'UNAUTHORIZED', 'detail': 'Current password is incorrect.'},
      );
    });
    await repository.restoreSession();
    await expectLater(
      repository.changePassword(
        currentPassword: 'wrong-password',
        newPassword: 'new-password',
      ),
      throwsA(
        isA<AuthFailure>().having(
          (error) => error.code,
          'code',
          'UNAUTHORIZED',
        ),
      ),
    );
    expect(storage.session, isNotNull);
    expect((await repository.currentUser()).email, 'user@example.com');
  });

  test('Successful password change clears local tokens after authenticated request', () async {
    storage.session = AuthSession.fromResponse(sessionJson());
    client.httpClientAdapter = StubApiAdapter((request) async {
      if (request.path.endsWith('/me')) return (200, userJson());
      expect(request.headers['Authorization'], 'Bearer access');
      expect(request.data, {
        'current_password': 'old-password',
        'new_password': 'new-password',
      });
      return (204, null);
    });
    await repository.restoreSession();
    await repository.changePassword(
      currentPassword: 'old-password',
      newPassword: 'new-password',
    );
    expect(storage.session, isNull);
  });

  test('Logout clears local tokens even if remote revocation fails', () async {
    storage.session = AuthSession.fromResponse(sessionJson());
    client.httpClientAdapter = StubApiAdapter((request) async {
      if (request.path.endsWith('/me')) return (200, userJson());
      expect(request.data, {'refresh_token': 'refresh-access'});
      expect(storage.session, isNull);
      return (503, {'code': 'SERVICE_UNAVAILABLE'});
    });
    await repository.restoreSession();
    await repository.logout();
    expect(await repository.restoreSession(), isNull);
  });

  test('Malformed success responses cannot authenticate', () async {
    client.httpClientAdapter = StubApiAdapter(
      (_) async => (200, {'access_token': 'only-one-field'}),
    );
    await expectLater(
      repository.login(email: 'user@example.com', password: 'password123'),
      throwsA(isA<AuthFailure>()),
    );
    expect(storage.session, isNull);
  });

  test('Failed persistence clears the old rotated token pair', () async {
    storage.session = AuthSession.fromResponse(sessionJson(expiresIn: 1));
    storage.failWrite = true;
    client.httpClientAdapter = StubApiAdapter(
      (_) async => (200, sessionJson(token: 'renewed')),
    );
    await expectLater(repository.restoreSession(), throwsA(isA<AuthFailure>()));
    expect(storage.session, isNull);
  });
}
