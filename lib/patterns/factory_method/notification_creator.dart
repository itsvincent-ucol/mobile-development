import 'fixit_notification.dart';
import 'notification_payload.dart';

abstract class NotificationCreator {
  FixItNotification createNotification(NotificationPayload payload);

  FixItNotification dispatchNotification(NotificationPayload payload) {
    if (payload.ticketId.trim().isEmpty) {
      throw ArgumentError('Ticket ID is required for notification dispatch');
    }
    if (payload.title.trim().isEmpty) {
      throw ArgumentError('Notification title cannot be empty');
    }
    return createNotification(payload);
  }
}
