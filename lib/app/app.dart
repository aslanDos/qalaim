import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_constants.dart';
import '../core/storage/theme_mode_storage.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/register_page.dart';
import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';

class QalaimApp extends StatelessWidget {
  const QalaimApp({required this.themeStorage, super.key});

  final ThemeModeStorage themeStorage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(storage: themeStorage),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          home: Builder(
            builder: (context) => LoginPage(
              onRegister: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (context) =>
                      RegisterPage(onLogin: () => Navigator.of(context).pop()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
