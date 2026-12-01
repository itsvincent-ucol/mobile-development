import '../model/fixit_event.dart';
import '../model/user_account.dart';
import '../patterns/creational/factory_method/fixit_notification.dart';
import '../repository/auth_repository.dart';
import '../repository/notification_repository.dart';
import 'base_viewmodel.dart';

class NotificationsViewModel extends BaseViewModel {
  final NotificationRepository _notificationRepository;
  final AuthRepository _authRepository;

  NotificationsViewModel({
    NotificationRepository? notificationRepository,
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
  })  : _notificationRepository =
            notificationRepository ?? FixItNotificationRepository(),
        _authRepository = authRepository ?? FixItAuthRepository() {
    subscribe<NotificationDispatchedEvent>((_) => safeNotify());
    subscribe<NotificationReadEvent>((_) => safeNotify());
    subscribe<NotificationDeletedEvent>((_) => safeNotify());
    subscribe<UserLoggedInEvent>((_) => safeNotify());
  }

  String get _roleLabel => _authRepository.activeAccount.role.displayName;

  List<FixItNotification> get notifications =>
      _notificationRepository.getNotificationsForRole(_roleLabel);

  int get unreadCount =>
      _notificationRepository.getUnreadCountForRole(_roleLabel);

  Future<void> markAsRead(String notificationId) async {
    await _notificationRepository.markAsRead(notificationId);
    safeNotify();
  }

  Future<void> markAllAsRead() async {
    await _notificationRepository.markAllAsRead(_roleLabel);
    safeNotify();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _notificationRepository.deleteNotification(notificationId);
    safeNotify();
  }

  Future<void> clearReadNotifications() async {
    await _notificationRepository.clearReadNotifications(_roleLabel);
    safeNotify();
  }
}
