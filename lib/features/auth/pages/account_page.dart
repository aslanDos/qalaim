import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_layout.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({required this.onChangePassword, super.key});

  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => AuthLayout(
      title: 'Аккаунт',
      subtitle: state.user?.email ?? '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthFeedback(error: state.error),
          OutlinedButton(
            onPressed: state.isSubmitting ? null : onChangePassword,
            child: const Text('Изменить пароль'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: state.isSubmitting
                ? null
                : context.read<AuthCubit>().logout,
            child: Text(state.isSubmitting ? 'Подождите…' : 'Выйти'),
          ),
        ],
      ),
    ),
  );
}
