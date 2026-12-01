import '../models/fixit_event.dart';
import '../models/user_account.dart';
import '../patterns/factory_method/fixit_notification.dart';
import 'base_viewmodel.dart';

class NotificationsViewModel extends BaseViewModel {
  NotificationsViewModel({
    super.session,
    super.eventBus,
  }) {
    subscribe<NotificationDispatchedEvent>((_) => safeNotify());
    subscribe<NotificationReadEvent>((_) => safeNotify());
    subscribe<UserLoggedInEvent>((_) => safeNotify());
  }

  List<FixItNotification> get notifications {
    final roleLabel = session.activeAccount.role.displayName;
    return session.notifications
        .where((item) => item.targetRoleLabel == roleLabel)
        .toList();
  }

  void markAsRead(String notificationId) {
    session.markNotificationRead(notificationId);
    publish(NotificationReadEvent(notificationId));
    safeNotify();
  }
}
