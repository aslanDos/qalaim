import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/app/app.dart';
import 'package:qalaim/features/auth/domain/auth_failure.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/in_memory_theme_mode_storage.dart';
import '../../../helpers/test_dependencies.dart';

void main() {
  Future<void> launch(
    WidgetTester tester,
    FakeAuthRepository repository,
  ) async {
    await tester.pumpWidget(
      QalaimApp(
        dependencies: createTestDependencies(
          themeStorage: InMemoryThemeModeStorage(),
          authRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Login validates input, shows API errors, and prevents duplicate submission',
    (tester) async {
      final repository = FakeAuthRepository();
      await launch(tester, repository);
      repository.failure = const AuthFailure('Неверный email или пароль.');
      await tester.tap(find.text('Войти'));
      await tester.pump();
      expect(find.text('Введите email'), findsOneWidget);
      expect(find.text('Введите пароль'), findsOneWidget);
      expect(repository.loginCalls, 0);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        ' user@example.com ',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.byTooltip('Показать пароль'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
        isFalse,
      );
      final pending = Completer<void>();
      repository.pending = pending.future;
      await tester.tap(find.text('Войти'));
      await tester.pump();
      expect(find.text('Подождите…'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      pending.complete();
      await tester.pumpAndSettle();
      expect(repository.lastEmail, 'user@example.com');
      expect(repository.loginCalls, 1);
      expect(find.text('Неверный email или пароль.'), findsOneWidget);
    },
  );

  testWidgets('Registration logs in and logout removes authenticated routes', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await launch(tester, repository);
    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(3));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(repository.registerCalls, 1);
    expect(find.text('Аккаунт'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('С возвращением'), findsOneWidget);
    expect(find.text('Аккаунт'), findsNothing);
  });

  testWidgets(
    'Registration validates on a small screen and preserves login input on back',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await launch(tester, FakeAuthRepository());
      await tester.enterText(
        find.byType(TextFormField).first,
        'user@example.com',
      );
      await tester.ensureVisible(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'short');
      await tester.enterText(find.byType(TextFormField).at(2), 'different');
      await tester.ensureVisible(find.text('Зарегистрироваться'));
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump();
      expect(
        find.text('Пароль должен содержать не менее 8 байт'),
        findsOneWidget,
      );
      expect(find.text('Пароли не совпадают'), findsOneWidget);
      await tester.ensureVisible(find.text('Уже есть аккаунт? Войти'));
      await tester.tap(find.text('Уже есть аккаунт? Войти'));
      await tester.pumpAndSettle();
      expect(find.text('user@example.com'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Password change returns to login with confirmation', (
    tester,
  ) async {
    final repository = FakeAuthRepository()..user = FakeAuthRepository.testUser;
    await launch(tester, repository);
    await tester.tap(find.text('Изменить пароль'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'old-password');
    await tester.enterText(find.byType(TextFormField).at(1), 'new-password');
    await tester.enterText(find.byType(TextFormField).at(2), 'new-password');
    await tester.ensureVisible(find.text('Сохранить пароль'));
    await tester.tap(find.text('Сохранить пароль'));
    await tester.pumpAndSettle();
    expect(find.text('С возвращением'), findsOneWidget);
    expect(find.text('Пароль изменён. Войдите снова.'), findsOneWidget);
  });
}
