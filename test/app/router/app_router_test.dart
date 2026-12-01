import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qalaim/app/app.dart';
import 'package:qalaim/app/router/app_routes.dart';
import 'package:qalaim/features/auth/cubit/auth_cubit.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';
import 'package:qalaim/features/auth/pages/account_page.dart';
import 'package:qalaim/features/auth/pages/login_page.dart';
import 'package:qalaim/features/auth/pages/session_recovery_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  testWidgets('Guards account routes and redirects auth routes after login', (
    tester,
  ) async {
    final services = createTestDependencies();
    addTearDown(services.reset);
    await tester.pumpWidget(QalaimApp(dependencies: services));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(LoginPage));
    final router = GoRouter.of(context);
    final auth = context.read<AuthCubit>();
    router.go(AppRoutes.changePassword);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    await auth.login(email: 'user@example.com', password: 'password123');
    await tester.pumpAndSettle();
    expect(find.byType(AccountPage), findsOneWidget);
    router.go(AppRoutes.register);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.account);
    await auth.logout();
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(router.canPop(), isFalse);
  });

  testWidgets(
    'Routes to recovery on restoration failure and retries successfully',
    (tester) async {
      final repository = FakeAuthRepository()
        ..failure = const AuthFailure('Offline');
      final services = createTestDependencies(authRepository: repository);
      addTearDown(services.reset);
      await tester.pumpWidget(QalaimApp(dependencies: services));
      await tester.pumpAndSettle();
      expect(find.byType(SessionRecoveryPage), findsOneWidget);
      final router = GoRouter.of(
        tester.element(find.byType(SessionRecoveryPage)),
      );
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.sessionRecovery,
      );
      repository.failure = null;
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    },
  );

  testWidgets(
    'Nested registration supports system back and preserves login input',
    (tester) async {
      final services = createTestDependencies();
      addTearDown(services.reset);
      await tester.pumpWidget(QalaimApp(dependencies: services));
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(find.byType(LoginPage)));
      await tester.enterText(
        find.byType(TextFormField).first,
        'user@example.com',
      );
      await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.register,
      );
      expect(router.canPop(), isTrue);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(find.text('user@example.com'), findsOneWidget);
    },
  );
}
