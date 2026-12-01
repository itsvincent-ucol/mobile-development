import '../model/fixit_event.dart';
import '../patterns/creational/factory_method/fixit_notification.dart';
import '../patterns/creational/singleton/session_manager.dart';

abstract class NotificationRepository {
  Stream<List<FixItNotification>> watchNotifications();

  List<FixItNotification> getNotificationsForRole(String roleLabel);

  int getUnreadCountForRole(String roleLabel);

  Future<void> dispatchNotification(FixItNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead(String roleLabel);

  Future<void> deleteNotification(String notificationId);

  Future<void> clearReadNotifications(String roleLabel);
}

class FixItNotificationRepository implements NotificationRepository {
  final FixItSessionManager _session;

  FixItNotificationRepository({FixItSessionManager? session})
      : _session = session ?? FixItSessionManager();

  @override
  Stream<List<FixItNotification>> watchNotifications() {
    return _session.eventBus.stream
        .where((event) =>
            event is NotificationDispatchedEvent ||
            event is NotificationReadEvent ||
            event is NotificationDeletedEvent)
        .map((_) => _session.notifications);
  }

  @override
  List<FixItNotification> getNotificationsForRole(String roleLabel) {
    return _session.notifications
        .where((item) => item.targetRoleLabel == roleLabel)
        .toList();
  }

  @override
  int getUnreadCountForRole(String roleLabel) {
    return _session.notifications
        .where((item) => !item.isRead && item.targetRoleLabel == roleLabel)
        .length;
  }

  @override
  Future<void> dispatchNotification(FixItNotification notification) async {
    _session.addNotification(notification);
    _session.eventBus.publish(NotificationDispatchedEvent(notification));
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    _session.markNotificationRead(notificationId);
    _session.eventBus.publish(NotificationReadEvent(notificationId));
  }

  @override
  Future<void> markAllAsRead(String roleLabel) async {
    _session.markAllNotificationsRead(roleLabel);
    _session.eventBus.publish(NotificationReadEvent('all'));
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    _session.deleteNotification(notificationId);
    _session.eventBus.publish(NotificationDeletedEvent(notificationId));
  }

  @override
  Future<void> clearReadNotifications(String roleLabel) async {
    _session.clearReadNotifications(roleLabel);
    _session.eventBus.publish(NotificationDeletedEvent('read'));
  }
}
