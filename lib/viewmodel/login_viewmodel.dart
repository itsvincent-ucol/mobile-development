import 'dart:async';

import '../data/response/api_response.dart';
import '../model/user_account.dart';
import '../repository/auth_repository.dart';
import '../state_machine/login_state_machine.dart';
import 'base_viewmodel.dart';

class LoginViewModel extends BaseViewModel {
  final AuthRepository _authRepository;
  final StreamController<LoginEffect> _effectController =
      StreamController<LoginEffect>.broadcast();

  UserRole _selectedRole = UserRole.user;
  bool _obscurePassword = true;
  LoginState _state = const LoginIdle();
  ApiResponse<UserAccount> _loginResponse = ApiResponse.notStarted();
  String _lastEmail = '';
  String _lastPassword = '';

  LoginViewModel({
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
    super.transitionLog,
  }) : _authRepository = authRepository ?? FixItAuthRepository();

  UserRole get selectedRole => _selectedRole;
  bool get obscurePassword => _obscurePassword;
  LoginState get state => _state;
  ApiResponse<UserAccount> get loginResponse => _loginResponse;
  List<UserAccount> get demoAccounts => _authRepository.demoAccounts;
  Stream<LoginEffect> get effects => _effectController.stream;
  bool get isLoading => _state is LoginLoading;

  void selectRole(UserRole role) {
    if (_selectedRole != role) {
      _selectedRole = role;
      safeNotify();
    }
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    safeNotify();
  }

  UserAccount applyDemoAccount(UserAccount demo) {
    _selectedRole = demo.role;
    _dispatch(const LoginInputChanged());
    return demo;
  }

  void onInputChanged() {
    if (_state is LoginError) {
      _dispatch(const LoginInputChanged());
    }
  }

  Future<UserAccount?> login(
    String email, {
    String password = 'fixit2026',
  }) async {
    _lastEmail = email.trim();
    _lastPassword = password;
    final previous = _state;
    _dispatch(LoginSubmitted(email: _lastEmail, password: _lastPassword));
    if (previous is LoginLoading || _state is! LoginLoading) {
      if (_state is LoginError) {
        final errorState = _state as LoginError;
        _loginResponse = ApiResponse.error(errorState.message);
        _emitEffect(ShowLoginErrorEffect(errorState.message));
        safeNotify();
      }
      return null;
    }

    _loginResponse = ApiResponse.loading();
    safeNotify();

    try {
      final account = await _authRepository.login(
        email: _lastEmail,
        password: _lastPassword,
        role: _selectedRole,
      );
      _dispatch(LoginResponseOk(account));
      _loginResponse = ApiResponse.completed(account);
      _emitEffect(NavigateToHomeEffect(account));
      safeNotify();
      return account;
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      _dispatch(LoginResponseFail(message));
      _loginResponse = ApiResponse.error(message);
      _emitEffect(ShowLoginErrorEffect(message));
      safeNotify();
      return null;
    }
  }

  Future<UserAccount?> retryLogin() async {
    if (_state is! LoginError) {
      return null;
    }
    return login(_lastEmail, password: _lastPassword);
  }

  void _dispatch(LoginEvent event) {
    final next = LoginStateMachine.reduce(_state, event);
    transitionLog.record(
      machineName: 'LoginStateMachine',
      previousState: _state.runtimeType.toString(),
      eventName: event.runtimeType.toString(),
      nextState: next.runtimeType.toString(),
      accepted: !identical(_state, next) && _state.runtimeType != next.runtimeType,
    );
    _state = next;
    safeNotify();
  }

  void _emitEffect(LoginEffect effect) {
    if (!_effectController.isClosed) {
      _effectController.add(effect);
    }
  }

  @override
  void dispose() {
    _effectController.close();
    super.dispose();
  }
}
