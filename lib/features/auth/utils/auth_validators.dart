abstract final class AuthValidators {
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Введите имя';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Введите email';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Введите корректный email';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Введите пароль';
    return null;
  }

  // Initial UI requirement; align with the API policy when it is connected.
  static String? registrationPassword(String? value) {
    final requiredError = loginPassword(value);
    if (requiredError != null) return requiredError;
    if (value!.length < 8) return 'Используйте не менее 8 символов';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Повторите пароль';
    if (value != password) return 'Пароли не совпадают';
    return null;
  }
}
