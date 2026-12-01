import '../model/fixit_event.dart';
import '../model/user_account.dart';
import '../repository/auth_repository.dart';
import 'base_viewmodel.dart';

class AccountViewModel extends BaseViewModel {
  final AuthRepository _authRepository;

  AccountViewModel({
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
  }) : _authRepository = authRepository ?? FixItAuthRepository() {
    subscribe<UserLoggedInEvent>((_) => safeNotify());
    subscribe<UserProfileUpdatedEvent>((_) => safeNotify());
  }

  UserAccount get activeAccount => _authRepository.activeAccount;
  bool get simulateNetworkError => _authRepository.simulateNetworkError;

  void toggleSimulateNetworkError(bool value) {
    _authRepository.setSimulateNetworkError(value);
    safeNotify();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String department,
  }) async {
    await _authRepository.updateProfile(
      name: name,
      phone: phone,
      department: department,
    );
    safeNotify();
  }

  Future<void> logout() async {
    await _authRepository.logout();
  }
}
