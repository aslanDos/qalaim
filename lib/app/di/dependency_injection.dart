import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/shared_preferences_theme_mode_storage.dart';
import '../../core/storage/theme_mode_storage.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/data/api_auth_repository.dart';
import '../../features/auth/data/auth_session_storage.dart';
import '../../features/auth/data/secure_auth_session_storage.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../config/app_config.dart';
import '../router/app_router.dart';
import '../theme/theme_cubit.dart';

final getIt = GetIt.instance;

/// Configure services before mounting the application.
/// An isolated container can be supplied for tests or another application scope.
Future<void> configureDependencies({
  GetIt? container,
  AppConfig? config,
}) async {
  final services = container ?? getIt;
  final appConfig = config ?? AppConfig.fromEnvironment();
  final preferences = await SharedPreferences.getInstance();

  services.registerSingleton<AppConfig>(appConfig);
  services.registerSingleton<SharedPreferences>(preferences);
  services.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  services.registerLazySingleton<Dio>(
    () => createApiClient(services<AppConfig>().apiBaseUri),
    dispose: (client) => client.close(force: true),
  );
  services.registerLazySingleton<ThemeModeStorage>(
    () => SharedPreferencesThemeModeStorage(services<SharedPreferences>()),
  );
  services.registerLazySingleton<AuthSessionStorage>(
    () => SecureAuthSessionStorage(
      storage: services<FlutterSecureStorage>(),
      serverOrigin: services<AppConfig>().apiBaseUri.origin,
    ),
  );
  services.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(
      client: services<Dio>(),
      storage: services<AuthSessionStorage>(),
    ),
  );
  registerPresentationDependencies(services);
}

/// Cubits belong to BlocProvider; AppRouter belongs to the mounted app view.
/// Registration never starts auth restoration or performs network requests.
void registerPresentationDependencies(GetIt services) {
  services.registerFactoryParam<AppRouter, AuthCubit, void>(
    (authCubit, _) => AppRouter(authCubit: authCubit),
  );
  services.registerFactory<ThemeCubit>(
    () => ThemeCubit(storage: services<ThemeModeStorage>()),
  );
  services.registerFactory<AuthCubit>(
    () => AuthCubit(repository: services<AuthRepository>()),
  );
}
