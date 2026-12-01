import 'dart:convert';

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
    if (utf8.encode(value).length > 72) {
      return 'Пароль не должен превышать 72 байта';
    }
    return null;
  }

  // The backend validates Go string length in bytes (bcrypt limit: 72).
  static String? registrationPassword(String? value) {
    final requiredError = loginPassword(value);
    if (requiredError != null) return requiredError;
    if (utf8.encode(value!).length < 8) {
      return 'Пароль должен содержать не менее 8 байт';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Повторите пароль';
    if (value != password) return 'Пароли не совпадают';
    return null;
  }
}
