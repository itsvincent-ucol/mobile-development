import '../models/fixit_event.dart';
import '../patterns/abstract_factory/dark_ui_factory.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../patterns/abstract_factory/light_ui_factory.dart';
import 'base_viewmodel.dart';

class AppViewModel extends BaseViewModel {
  FixItUiFactory _uiFactory = const LightFixItUiFactory();

  AppViewModel({
    super.session,
    super.eventBus,
  }) {
    subscribe<UserLoggedInEvent>((_) => safeNotify());
    subscribe<UserLoggedOutEvent>((_) => safeNotify());
  }

  bool get isLoggedIn => session.isLoggedIn;
  FixItUiFactory get uiFactory => _uiFactory;

  void toggleTheme() {
    _uiFactory = _uiFactory.isDark
        ? const LightFixItUiFactory()
        : const DarkFixItUiFactory();
    publish(ThemeChangedEvent(_uiFactory.isDark));
    safeNotify();
  }
}
