import '../model/user_account.dart';

sealed class LoginState {
  const LoginState();
}

class LoginIdle extends LoginState {
  const LoginIdle();
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  final UserAccount account;

  const LoginSuccess(this.account);
}

class LoginError extends LoginState {
  final String message;

  const LoginError(this.message);
}

sealed class LoginEvent {
  const LoginEvent();
}

class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;

  const LoginSubmitted({
    required this.email,
    required this.password,
  });
}

class LoginResponseOk extends LoginEvent {
  final UserAccount account;

  const LoginResponseOk(this.account);
}

class LoginResponseFail extends LoginEvent {
  final String message;

  const LoginResponseFail(this.message);
}

class LoginRetryRequested extends LoginEvent {
  const LoginRetryRequested();
}

class LoginInputChanged extends LoginEvent {
  const LoginInputChanged();
}

sealed class LoginEffect {
  const LoginEffect();
}

class NavigateToHomeEffect extends LoginEffect {
  final UserAccount account;

  const NavigateToHomeEffect(this.account);
}

class ShowLoginErrorEffect extends LoginEffect {
  final String message;

  const ShowLoginErrorEffect(this.message);
}

class LoginStateMachine {
  static bool isValidCredentials(String email, String password) {
    return email.trim().contains('@') && password.trim().length >= 6;
  }

  static LoginState reduce(LoginState state, LoginEvent event) {
    return switch ((state, event)) {
      (LoginIdle(), LoginSubmitted(:final email, :final password)) =>
        isValidCredentials(email, password)
            ? const LoginLoading()
            : const LoginError('Email harus mengandung @ dan sandi minimal 6 karakter.'),
      (LoginError(), LoginSubmitted(:final email, :final password)) =>
        isValidCredentials(email, password)
            ? const LoginLoading()
            : const LoginError('Email harus mengandung @ dan sandi minimal 6 karakter.'),
      (LoginLoading(), LoginResponseOk(:final account)) => LoginSuccess(account),
      (LoginLoading(), LoginResponseFail(:final message)) => LoginError(message),
      (LoginError(), LoginRetryRequested()) => const LoginLoading(),
      (LoginError(), LoginInputChanged()) => const LoginIdle(),
      _ => state,
    };
  }
}
