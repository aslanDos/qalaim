import 'package:get_it/get_it.dart';
import 'package:qalaim/app/di/dependency_injection.dart';
import 'package:qalaim/core/storage/theme_mode_storage.dart';
import 'package:qalaim/features/auth/domain/auth_repository.dart';

import 'fake_auth_repository.dart';
import 'in_memory_theme_mode_storage.dart';

GetIt createTestDependencies({
  AuthRepository? authRepository,
  ThemeModeStorage? themeStorage,
}) {
  final services = GetIt.asNewInstance();
  services.registerSingleton<AuthRepository>(
    authRepository ?? FakeAuthRepository(),
  );
  services.registerSingleton<ThemeModeStorage>(
    themeStorage ?? InMemoryThemeModeStorage(),
  );
  registerPresentationDependencies(services);
  return services;
}
