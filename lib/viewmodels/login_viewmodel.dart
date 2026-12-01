import '../models/fixit_event.dart';
import '../models/user_account.dart';
import 'base_viewmodel.dart';

class LoginViewModel extends BaseViewModel {
  UserRole _selectedRole = UserRole.user;
  bool _obscurePassword = true;

  LoginViewModel({
    super.session,
    super.eventBus,
  });

  UserRole get selectedRole => _selectedRole;
  bool get obscurePassword => _obscurePassword;
  List<UserAccount> get demoAccounts => session.demoAccounts;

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
    safeNotify();
    return demo;
  }

  UserAccount login(String email) {
    final account = session.login(email: email, role: _selectedRole);
    publish(UserLoggedInEvent(account));
    return account;
  }
}
