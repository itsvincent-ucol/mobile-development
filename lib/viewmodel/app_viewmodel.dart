import '../model/fixit_event.dart';
import '../patterns/creational/abstract_factory/dark_ui_factory.dart';
import '../patterns/creational/abstract_factory/fixit_ui_factory.dart';
import '../patterns/creational/abstract_factory/light_ui_factory.dart';
import '../repository/auth_repository.dart';
import 'base_viewmodel.dart';

class AppViewModel extends BaseViewModel {
  final AuthRepository _authRepository;
  FixItUiFactory _uiFactory = const LightFixItUiFactory();

  AppViewModel({
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
  }) : _authRepository = authRepository ?? FixItAuthRepository() {
    subscribe<UserLoggedInEvent>((_) => safeNotify());
    subscribe<UserLoggedOutEvent>((_) => safeNotify());
    subscribe<UserProfileUpdatedEvent>((_) => safeNotify());
  }

  bool get isLoggedIn => _authRepository.isLoggedIn;
  FixItUiFactory get uiFactory => _uiFactory;

  void toggleTheme() {
    _uiFactory = _uiFactory.isDark
        ? const LightFixItUiFactory()
        : const DarkFixItUiFactory();
    publish(ThemeChangedEvent(_uiFactory.isDark));
    safeNotify();
  }
}
