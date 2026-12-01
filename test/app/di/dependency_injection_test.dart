import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:qalaim/app/app.dart';
import 'package:qalaim/app/config/app_config.dart';
import 'package:qalaim/app/di/dependency_injection.dart';
import 'package:qalaim/app/theme/theme_cubit.dart';
import 'package:qalaim/core/storage/theme_mode_storage.dart';
import 'package:qalaim/features/auth/cubit/auth_cubit.dart';
import 'package:qalaim/features/auth/data/auth_session_storage.dart';
import 'package:qalaim/features/auth/domain/auth_repository.dart';
import 'package:qalaim/features/auth/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Registers a complete service graph and restores preferences before Cubit creation', () async {
    SharedPreferences.setMockInitialValues({'appearance.theme_mode': 'dark'});
    final services = GetIt.asNewInstance();
    addTearDown(services.reset);
    final config = AppConfig(apiBaseUrl: 'https://api.example.test');
    await configureDependencies(container: services, config: config);

    expect(services<AppConfig>(), same(config));
    expect(services<Dio>().options.baseUrl, 'https://api.example.test');
    expect(services<AuthRepository>(), same(services<AuthRepository>()));
    expect(
      services<AuthSessionStorage>(),
      same(services<AuthSessionStorage>()),
    );
    expect(services<ThemeModeStorage>().read(), ThemeMode.dark);

    final first = services<ThemeCubit>();
    final second = services<ThemeCubit>();
    expect(first, isNot(same(second)));
    expect(first.state, ThemeMode.dark);
    await first.close();
    expect(second.isClosed, isFalse);
    await second.close();

    final auth = services<AuthCubit>();
    await auth.close();
    final nextAuth = services<AuthCubit>();
    expect(nextAuth.isClosed, isFalse);
    await nextAuth.close();
  });

  testWidgets(
    'App providers close factory Cubits without closing future instances',
    (tester) async {
      final services = createTestDependencies();
      addTearDown(services.reset);
      await tester.pumpWidget(QalaimApp(dependencies: services));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(LoginPage));
      final auth = context.read<AuthCubit>();
      final theme = context.read<ThemeCubit>();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(auth.isClosed, isTrue);
      expect(theme.isClosed, isTrue);
      final newTheme = services<ThemeCubit>();
      expect(newTheme.isClosed, isFalse);
      await newTheme.close();
    },
  );
}
