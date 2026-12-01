import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../core/constants/app_constants.dart';
import '../features/auth/cubit/auth_cubit.dart';
import 'di/dependency_injection.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';

class QalaimApp extends StatelessWidget {
  const QalaimApp({this.dependencies, super.key});

  final GetIt? dependencies;

  @override
  Widget build(BuildContext context) {
    final services = dependencies ?? getIt;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => services<ThemeCubit>()),
        BlocProvider(create: (_) => services<AuthCubit>()..restoreSession()),
      ],
      child: _AppView(services: services),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView({required this.services});
  final GetIt services;

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = widget.services<AppRouter>(param1: context.read<AuthCubit>());
  }

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeMode>(
    builder: (context, themeMode) => MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: _appRouter.router,
    ),
  );
}
