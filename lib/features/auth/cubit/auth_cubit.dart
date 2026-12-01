import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this._repository}) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> restoreSession() async {
    if (state.isSubmitting) return;
    emit(const AuthState(isSubmitting: true));
    try {
      final user = await _repository.restoreSession();
      if (isClosed) return;
      emit(
        AuthState(
          status: user == null
              ? AuthStatus.unauthenticated
              : AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(AuthState(status: AuthStatus.unavailable, error: _message(error)));
      }
    }
  }

  void clearFeedback() {
    if (!state.isSubmitting) emit(state.copyWith());
  }

  Future<void> login({required String email, required String password}) =>
      _authenticate(
        () => _repository.login(email: email.trim(), password: password),
      );

  Future<void> register({required String email, required String password}) =>
      _authenticate(
        () => _repository.register(email: email.trim(), password: password),
      );

  Future<void> _authenticate(Future<AuthUser> Function() action) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      final user = await action();
      if (!isClosed) {
        emit(AuthState(status: AuthStatus.authenticated, user: user));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          AuthState(status: AuthStatus.unauthenticated, error: _message(error)),
        );
      }
    }
  }

  Future<void> logout() async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      await _repository.logout();
      if (!isClosed) emit(const AuthState(status: AuthStatus.unauthenticated));
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false, error: _message(error)));
      }
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isSubmitting) return false;
    emit(state.copyWith(isSubmitting: true));
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (!isClosed) {
        emit(
          const AuthState(
            status: AuthStatus.unauthenticated,
            notice: 'Пароль изменён. Войдите снова.',
          ),
        );
      }
      return true;
    } catch (error) {
      if (!isClosed) {
        if (error is AuthFailure && error.code == 'SESSION_EXPIRED') {
          emit(
            AuthState(status: AuthStatus.unauthenticated, error: error.message),
          );
        } else {
          emit(state.copyWith(isSubmitting: false, error: _message(error)));
        }
      }
      return false;
    }
  }

  String _message(Object error) => error is AuthFailure
      ? error.message
      : 'Не удалось выполнить действие. Попробуйте ещё раз.';
}
