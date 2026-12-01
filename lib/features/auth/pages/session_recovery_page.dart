import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_layout.dart';

class SessionRecoveryPage extends StatelessWidget {
  const SessionRecoveryPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => AuthLayout(
      title: 'Не удалось восстановить сессию',
      subtitle: state.error ?? 'Попробуйте ещё раз.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: state.isSubmitting
                ? null
                : context.read<AuthCubit>().restoreSession,
            child: Text(state.isSubmitting ? 'Подождите…' : 'Повторить'),
          ),
          TextButton(
            onPressed: state.isSubmitting
                ? null
                : context.read<AuthCubit>().logout,
            child: const Text('Выйти из аккаунта'),
          ),
        ],
      ),
    ),
  );
}
