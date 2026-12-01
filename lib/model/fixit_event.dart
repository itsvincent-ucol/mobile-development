import '../patterns/creational/factory_method/fixit_notification.dart';
import 'it_ticket.dart';
import 'ticket_enums.dart';
import 'ticket_message.dart';
import 'user_account.dart';

sealed class FixItEvent {
  final DateTime occurredAt;

  FixItEvent({DateTime? occurredAt})
      : occurredAt = occurredAt ?? DateTime.now();
}

class UserLoggedInEvent extends FixItEvent {
  final UserAccount account;

  UserLoggedInEvent(this.account);
}

class UserLoggedOutEvent extends FixItEvent {
  UserLoggedOutEvent();
}

class UserProfileUpdatedEvent extends FixItEvent {
  final UserAccount account;

  UserProfileUpdatedEvent(this.account);
}

class ThemeChangedEvent extends FixItEvent {
  final bool isDark;

  ThemeChangedEvent(this.isDark);
}

class TicketCreatedEvent extends FixItEvent {
  final ItTicket ticket;

  TicketCreatedEvent(this.ticket);
}

class TicketUpdatedEvent extends FixItEvent {
  final ItTicket ticket;

  TicketUpdatedEvent(this.ticket);
}

class TicketDeletedEvent extends FixItEvent {
  final String ticketId;

  TicketDeletedEvent(this.ticketId);
}

class TicketStatusChangedEvent extends FixItEvent {
  final String ticketId;
  final TicketStatus newStatus;

  TicketStatusChangedEvent({
    required this.ticketId,
    required this.newStatus,
  });
}

class TicketMessageSentEvent extends FixItEvent {
  final String ticketId;
  final TicketMessage message;

  TicketMessageSentEvent({
    required this.ticketId,
    required this.message,
  });
}

class TicketMessageDeletedEvent extends FixItEvent {
  final String ticketId;
  final String messageId;

  TicketMessageDeletedEvent({
    required this.ticketId,
    required this.messageId,
  });
}

class SelfServiceSolvedEvent extends FixItEvent {
  final int totalSelfSolved;

  SelfServiceSolvedEvent(this.totalSelfSolved);
}

class NotificationDispatchedEvent extends FixItEvent {
  final FixItNotification notification;

  NotificationDispatchedEvent(this.notification);
}

class NotificationReadEvent extends FixItEvent {
  final String notificationId;

  NotificationReadEvent(this.notificationId);
}

class NotificationDeletedEvent extends FixItEvent {
  final String notificationId;

  NotificationDeletedEvent(this.notificationId);
}

class TemplateChangedEvent extends FixItEvent {
  TemplateChangedEvent();
}
