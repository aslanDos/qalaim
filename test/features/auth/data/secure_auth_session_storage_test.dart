import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/features/auth/data/auth_session.dart';
import 'package:qalaim/features/auth/data/secure_auth_session_storage.dart';

import '../../../helpers/auth_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  SecureAuthSessionStorage storage(String origin) => SecureAuthSessionStorage(
    storage: const FlutterSecureStorage(),
    serverOrigin: origin,
  );

  test(
    'Round-trips a token pair and isolates sessions by backend origin',
    () async {
      final first = storage('https://first.example');
      final second = storage('https://second.example');
      await first.write(AuthSession.fromResponse(sessionJson()));
      expect((await first.read())?.user.email, 'user@example.com');
      expect(await second.read(), isNull);
      await first.clear();
      expect(await first.read(), isNull);
    },
  );

  test('Discards corrupt stored JSON instead of crashing at startup', () async {
    const key = 'auth.session.v1.https%3A%2F%2Ffirst.example';
    FlutterSecureStorage.setMockInitialValues({key: '{broken-json'});
    expect(await storage('https://first.example').read(), isNull);
    expect(await const FlutterSecureStorage().read(key: key), isNull);
  });
  test('Missing native plugin reports a specific storage failure', () async {
    final store = SecureAuthSessionStorage(
      storage: _UnavailableStorage(MissingPluginException()),
      serverOrigin: 'https://first.example',
    );
    await expectLater(
      store.read(),
      throwsA(
        isA<AuthFailure>().having(
          (error) => error.code,
          'code',
          'NATIVE_STORAGE_UNAVAILABLE',
        ),
      ),
    );
  });

  test(
    'Keychain failures hide platform details and retain a specific error code',
    () async {
      final store = SecureAuthSessionStorage(
        storage: _UnavailableStorage(
          PlatformException(
            code: 'keychain-error',
            message: 'Private platform details',
          ),
        ),
        serverOrigin: 'https://first.example',
      );
      await expectLater(
        store.read(),
        throwsA(
          isA<AuthFailure>()
              .having(
                (error) => error.code,
                'code',
                'SECURE_STORAGE_UNAVAILABLE',
              )
              .having(
                (error) => error.message.contains('Private platform details'),
                'private details',
                isFalse,
              ),
        ),
      );
    },
  );
}

class _UnavailableStorage extends FlutterSecureStorage {
  const _UnavailableStorage(this.error);
  final Exception error;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw error;
}
