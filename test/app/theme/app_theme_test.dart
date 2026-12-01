import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/app/app.dart';
import 'package:qalaim/app/theme/theme_cubit.dart';
import 'package:qalaim/core/theme/app_colors.dart';
import 'package:qalaim/features/auth/pages/login_page.dart';

import '../../helpers/in_memory_theme_mode_storage.dart';
import '../../helpers/test_dependencies.dart';
import '../../helpers/fake_auth_repository.dart';

void main() {
  testWidgets(
    'Restores dark on first frame and updates theme without losing input',
    (tester) async {
      await tester.pumpWidget(
        QalaimApp(
          dependencies: createTestDependencies(
            authRepository: FakeAuthRepository(),
            themeStorage: InMemoryThemeModeStorage(ThemeMode.dark),
          ),
        ),
      );
      await tester.pumpAndSettle();
      BuildContext context() => tester.element(find.byType(LoginPage));
      expect(Theme.of(context()).brightness, Brightness.dark);
      expect(
        Theme.of(context()).extension<AppColors>()!.backgroundPrimary,
        const Color(0xFF0A0A0A),
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'user@example.com',
      );
      await context().read<ThemeCubit>().setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(Theme.of(context()).brightness, Brightness.light);
      expect(find.text('user@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'System mode follows device changes and manual mode overrides them',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        QalaimApp(
          dependencies: createTestDependencies(
            authRepository: FakeAuthRepository(),
            themeStorage: InMemoryThemeModeStorage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      BuildContext context() => tester.element(find.byType(LoginPage));
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(Theme.of(context()).brightness, Brightness.dark);
      await context().read<ThemeCubit>().setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(Theme.of(context()).brightness, Brightness.light);
    },
  );
}
