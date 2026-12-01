import '../models/fixit_event.dart';
import '../models/user_account.dart';
import 'base_viewmodel.dart';

class AccountViewModel extends BaseViewModel {
  AccountViewModel({
    super.session,
    super.eventBus,
  });

  UserAccount get activeAccount => session.activeAccount;

  void logout() {
    session.logout();
    publish(UserLoggedOutEvent());
  }
}
