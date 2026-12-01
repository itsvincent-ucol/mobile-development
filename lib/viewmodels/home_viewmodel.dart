import '../models/fixit_event.dart';
import '../models/it_ticket.dart';
import '../models/ticket_enums.dart';
import '../models/user_account.dart';
import 'base_viewmodel.dart';

class HomeViewModel extends BaseViewModel {
  TicketStatus? _statusFilter;

  HomeViewModel({
    super.session,
    super.eventBus,
  }) {
    subscribe<UserLoggedInEvent>((_) => safeNotify());
    subscribe<TicketCreatedEvent>((_) => safeNotify());
    subscribe<TicketStatusChangedEvent>((_) => safeNotify());
    subscribe<SelfServiceSolvedEvent>((_) => safeNotify());
    subscribe<NotificationDispatchedEvent>((_) => safeNotify());
    subscribe<NotificationReadEvent>((_) => safeNotify());
  }

  UserAccount get activeAccount => session.activeAccount;
  bool get canCreateReport => activeAccount.role == UserRole.user;
  TicketStatus? get statusFilter => _statusFilter;
  List<ItTicket> get allTickets => session.tickets;
  int get selfSolvedCount => session.selfSolvedCount;
  int get unreadNotificationCount => session.unreadNotificationCount;

  int get openCount =>
      allTickets.where((t) => t.status == TicketStatus.open).length;

  int get inProgressCount =>
      allTickets.where((t) => t.status == TicketStatus.inProgress).length;

  int get resolvedCount =>
      allTickets.where((t) => t.status == TicketStatus.resolved).length;

  List<ItTicket> get urgentOpenTickets => allTickets
      .where(
        (t) =>
            t.urgency == TicketUrgency.high && t.status != TicketStatus.resolved,
      )
      .toList();

  List<ItTicket> get filteredTickets {
    if (_statusFilter == null) {
      return allTickets;
    }
    return allTickets
        .where((ticket) => ticket.status == _statusFilter)
        .toList();
  }

  void setStatusFilter(TicketStatus? status) {
    if (_statusFilter != status) {
      _statusFilter = status;
      safeNotify();
    }
  }
}
