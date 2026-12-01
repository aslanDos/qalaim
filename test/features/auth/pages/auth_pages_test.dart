import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalaim/app/app.dart';
import 'package:qalaim/features/auth/pages/register_page.dart';

import '../../../helpers/in_memory_theme_mode_storage.dart';

void main() {
  testWidgets(
    'Login validates fields and reports missing API for valid input',
    (tester) async {
      await tester.pumpWidget(
        QalaimApp(themeStorage: InMemoryThemeModeStorage()),
      );
      await tester.tap(find.text('Войти'));
      await tester.pump();
      expect(find.text('Введите email'), findsOneWidget);
      expect(find.text('Введите пароль'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'bad-email');
      await tester.pump();
      expect(find.text('Введите корректный email'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.byTooltip('Показать пароль'));
      await tester.pump();
      expect(find.byTooltip('Скрыть пароль'), findsOneWidget);
      final password = tester.widget<TextField>(find.byType(TextField).at(1));
      expect(password.obscureText, isFalse);

      await tester.tap(find.text('Войти'));
      await tester.pump();
      expect(
        find.text('Вход пока недоступен: API авторизации ещё не подключён.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Login opens registration and returns without losing email', (
    tester,
  ) async {
    await tester.pumpWidget(
      QalaimApp(themeStorage: InMemoryThemeModeStorage()),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);
    await tester.ensureVisible(find.text('Уже есть аккаунт? Войти'));
    await tester.tap(find.text('Уже есть аккаунт? Войти'));
    await tester.pumpAndSettle();
    expect(find.text('С возвращением'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets(
    'Registration checks password length and confirmation on small screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home: RegisterPage(onLogin: () {})));
      await tester.enterText(find.byType(TextFormField).at(0), 'Аслан');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'short');
      await tester.enterText(find.byType(TextFormField).at(3), 'different');
      await tester.ensureVisible(find.text('Зарегистрироваться'));
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump();
      expect(find.text('Используйте не менее 8 символов'), findsOneWidget);
      expect(find.text('Пароли не совпадают'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(2), 'long-password');
      await tester.enterText(find.byType(TextFormField).at(3), 'long-password');
      await tester.ensureVisible(find.text('Зарегистрироваться'));
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump();
      expect(
        find.text(
          'Регистрация пока недоступна: API авторизации ещё не подключён.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
