import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_password_field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({required this.onBack, super.key});
  final VoidCallback onBack;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<AuthCubit>();
    if (cubit.state.isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await cubit.changePassword(
      currentPassword: _current.text,
      newPassword: _next.text,
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => AuthLayout(
      title: 'Изменить пароль',
      subtitle: 'После изменения пароля потребуется войти снова.',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AbsorbPointer(
          absorbing: state.isSubmitting,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthFeedback(error: state.error),
              AuthPasswordField(
                controller: _current,
                label: 'Текущий пароль',
                validator: AuthValidators.loginPassword,
              ),
              const SizedBox(height: 16),
              AuthPasswordField(
                controller: _next,
                label: 'Новый пароль',
                validator: AuthValidators.registrationPassword,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 16),
              AuthPasswordField(
                controller: _confirmation,
                label: 'Повторите пароль',
                validator: (value) =>
                    AuthValidators.confirmPassword(value, _next.text),
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: state.isSubmitting ? null : _submit,
                child: Text(
                  state.isSubmitting ? 'Подождите…' : 'Сохранить пароль',
                ),
              ),
              TextButton(
                onPressed: state.isSubmitting ? null : widget.onBack,
                child: const Text('Назад'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
