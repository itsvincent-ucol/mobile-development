import 'concrete_notifications.dart';
import 'fixit_notification.dart';
import 'notification_creator.dart';
import 'notification_payload.dart';

class UrgentAlertCreator extends NotificationCreator {
  @override
  FixItNotification createNotification(NotificationPayload payload) {
    return UrgentAlertNotification(
      id: payload.id,
      ticketId: payload.ticketId,
      title: payload.title,
      body: payload.body,
      targetRoleLabel: payload.targetRoleLabel,
      createdAt: DateTime.now(),
    );
  }
}

class StatusUpdateCreator extends NotificationCreator {
  @override
  FixItNotification createNotification(NotificationPayload payload) {
    return StatusUpdateNotification(
      id: payload.id,
      ticketId: payload.ticketId,
      title: payload.title,
      body: payload.body,
      targetRoleLabel: payload.targetRoleLabel,
      createdAt: DateTime.now(),
    );
  }
}

class DueDateReminderCreator extends NotificationCreator {
  @override
  FixItNotification createNotification(NotificationPayload payload) {
    return DueDateReminderNotification(
      id: payload.id,
      ticketId: payload.ticketId,
      title: payload.title,
      body: payload.body,
      targetRoleLabel: payload.targetRoleLabel,
      createdAt: DateTime.now(),
    );
  }
}
