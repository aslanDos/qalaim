import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import '../../features/auth/pages/account_page.dart';
import '../../features/auth/pages/change_password_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/auth/pages/session_recovery_page.dart';
import 'app_routes.dart';

/// Own one router and auth subscription for the lifetime of the mounted app.
class AppRouter {
  AppRouter({required AuthCubit authCubit}) {
    _refresh = _AuthRefresh(authCubit);
    router = GoRouter(
      initialLocation: AppRoutes.loading,
      refreshListenable: _refresh,
      redirect: (context, state) {
        final path = state.uri.path;
        return switch (authCubit.state.status) {
          AuthStatus.restoring =>
            path == AppRoutes.loading ? null : AppRoutes.loading,
          AuthStatus.unavailable =>
            path == AppRoutes.sessionRecovery
                ? null
                : AppRoutes.sessionRecovery,
          AuthStatus.unauthenticated =>
            path == AppRoutes.login || path == AppRoutes.register
                ? null
                : AppRoutes.login,
          AuthStatus.authenticated =>
            path == AppRoutes.loading ||
                    path == AppRoutes.sessionRecovery ||
                    path == AppRoutes.login ||
                    path == AppRoutes.register
                ? AppRoutes.account
                : null,
        };
      },
      routes: [
        GoRoute(
          path: AppRoutes.loading,
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
        GoRoute(
          path: AppRoutes.sessionRecovery,
          builder: (_, _) => const SessionRecoveryPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, _) => LoginPage(
            onRegister: () {
              authCubit.clearFeedback();
              context.go(AppRoutes.register);
            },
          ),
          routes: [
            GoRoute(
              path: 'register',
              builder: (context, _) => RegisterPage(
                onLogin: () {
                  authCubit.clearFeedback();
                  context.go(AppRoutes.login);
                },
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.account,
          builder: (context, _) => AccountPage(
            onChangePassword: () {
              authCubit.clearFeedback();
              context.go(AppRoutes.changePassword);
            },
          ),
          routes: [
            GoRoute(
              path: 'change-password',
              builder: (context, _) => ChangePasswordPage(
                onBack: () {
                  authCubit.clearFeedback();
                  context.go(AppRoutes.account);
                },
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (context, _) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Страница не найдена'),
                TextButton(
                  onPressed: () => context.go(AppRoutes.account),
                  child: const Text('На главную'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  late final GoRouter router;
  late final _AuthRefresh _refresh;

  void dispose() {
    router.dispose();
    _refresh.dispose();
  }
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(AuthCubit cubit) {
    _subscription = cubit.stream
        .map((state) => state.status)
        .distinct()
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthStatus> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
