import 'fixit_notification.dart';

class UrgentAlertNotification extends FixItNotification {
  UrgentAlertNotification({
    required super.id,
    required super.ticketId,
    required super.title,
    required super.body,
    required super.targetRoleLabel,
    required super.createdAt,
    super.isRead,
  });

  @override
  String get channelName => 'urgent_alerts';

  @override
  String get soundProfile => 'urgent_siren.wav';

  @override
  bool get isHighPriority => true;

  @override
  String get categoryLabel => 'HIGH URGENCY';
}

class StatusUpdateNotification extends FixItNotification {
  StatusUpdateNotification({
    required super.id,
    required super.ticketId,
    required super.title,
    required super.body,
    required super.targetRoleLabel,
    required super.createdAt,
    super.isRead,
  });

  @override
  String get channelName => 'ticket_updates';

  @override
  String get soundProfile => 'chime_soft.wav';

  @override
  bool get isHighPriority => false;

  @override
  String get categoryLabel => 'STATUS UPDATE';
}

class DueDateReminderNotification extends FixItNotification {
  DueDateReminderNotification({
    required super.id,
    required super.ticketId,
    required super.title,
    required super.body,
    required super.targetRoleLabel,
    required super.createdAt,
    super.isRead,
  });

  @override
  String get channelName => 'sla_reminders';

  @override
  String get soundProfile => 'reminder_bell.wav';

  @override
  bool get isHighPriority => true;

  @override
  String get categoryLabel => 'DUE DATE REMINDER';
}
