import '../patterns/factory_method/fixit_notification.dart';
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

class ThemeChangedEvent extends FixItEvent {
  final bool isDark;

  ThemeChangedEvent(this.isDark);
}

class TicketCreatedEvent extends FixItEvent {
  final ItTicket ticket;

  TicketCreatedEvent(this.ticket);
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
