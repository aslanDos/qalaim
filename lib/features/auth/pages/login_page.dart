import 'package:flutter/material.dart';

import '../utils/auth_validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onRegister, super.key});

  final VoidCallback onRegister;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Вход пока недоступен: API авторизации ещё не подключён.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'С возвращением',
      subtitle: 'Войдите в свой аккаунт',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                validator: AuthValidators.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              AuthPasswordField(
                controller: _passwordController,
                validator: AuthValidators.loginPassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: const Text('Войти')),
              const SizedBox(height: 12),
              TextButton(
                onPressed: widget.onRegister,
                child: const Text('Нет аккаунта? Зарегистрироваться'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
