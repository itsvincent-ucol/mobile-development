import '../model/fixit_event.dart';
import '../model/user_account.dart';
import '../patterns/creational/singleton/session_manager.dart';

abstract class AuthRepository {
  bool get isLoggedIn;
  UserAccount get activeAccount;
  List<UserAccount> get demoAccounts;
  bool get simulateNetworkError;

  void setSimulateNetworkError(bool value);

  Stream<UserAccount?> watchAuthState();

  Future<UserAccount> login({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<UserAccount> updateProfile({
    required String name,
    required String phone,
    required String department,
  });

  Future<void> logout();
}

class FixItAuthRepository implements AuthRepository {
  final FixItSessionManager _session;

  FixItAuthRepository({FixItSessionManager? session})
      : _session = session ?? FixItSessionManager();

  @override
  bool get isLoggedIn => _session.isLoggedIn;

  @override
  UserAccount get activeAccount => _session.activeAccount;

  @override
  List<UserAccount> get demoAccounts => _session.demoAccounts;

  @override
  bool get simulateNetworkError => _session.simulateNetworkError;

  @override
  void setSimulateNetworkError(bool value) {
    _session.setSimulateNetworkError(value);
  }

  @override
  Stream<UserAccount?> watchAuthState() {
    return _session.eventBus.stream
        .where((event) =>
            event is UserLoggedInEvent ||
            event is UserLoggedOutEvent ||
            event is UserProfileUpdatedEvent)
        .map((event) {
      if (event is UserLoggedInEvent) {
        return event.account;
      }
      if (event is UserProfileUpdatedEvent) {
        return event.account;
      }
      return null;
    });
  }

  @override
  Future<UserAccount> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (_session.simulateNetworkError) {
      throw Exception('Simulasi gangguan koneksi jaringan saat login.');
    }
    if (!email.contains('@') || password.trim().length < 6) {
      throw Exception('Email harus valid dan kata sandi minimal 6 karakter.');
    }
    final account = _session.login(email: email, role: role);
    _session.eventBus.publish(UserLoggedInEvent(account));
    return account;
  }

  @override
  Future<UserAccount> updateProfile({
    required String name,
    required String phone,
    required String department,
  }) async {
    final updated = _session.updateProfile(
      name: name,
      phone: phone,
      department: department,
    );
    _session.eventBus.publish(UserProfileUpdatedEvent(updated));
    return updated;
  }

  @override
  Future<void> logout() async {
    _session.logout();
    _session.eventBus.publish(UserLoggedOutEvent());
  }
}
