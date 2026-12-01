import '../data/response/api_response.dart';
import '../model/fixit_event.dart';
import '../model/it_ticket.dart';
import '../model/ticket_enums.dart';
import '../model/user_account.dart';
import '../patterns/behavioral/command/concrete_ticket_commands.dart';
import '../patterns/behavioral/command/ticket_command_invoker.dart';
import '../patterns/behavioral/observer/fixit_observer.dart';
import '../patterns/behavioral/observer/ticket_subject.dart';
import '../patterns/behavioral/strategy/ticket_sort_strategy.dart';
import '../repository/ai_diagnosis_repository.dart';
import '../repository/auth_repository.dart';
import '../repository/notification_repository.dart';
import '../repository/ticket_repository.dart';
import '../state_machine/ticket_fetch_state_machine.dart';
import 'base_viewmodel.dart';

class HomeViewModel extends BaseViewModel {
  final TicketRepository _ticketRepository;
  final AuthRepository _authRepository;
  final NotificationRepository _notificationRepository;
  final AiDiagnosisRepository _aiDiagnosisRepository;
  final TicketSubject _ticketSubject = TicketSubject();
  final TicketCommandInvoker _commandInvoker = TicketCommandInvoker();

  TicketStatus? _statusFilter;
  TicketSortStrategy _sortStrategy = const SlaUrgencySortStrategy();
  TicketFetchState _fetchState = const TicketFetchIdle();
  ApiResponse<List<ItTicket>> _ticketsResponse = ApiResponse.notStarted();

  HomeViewModel({
    TicketRepository? ticketRepository,
    AuthRepository? authRepository,
    NotificationRepository? notificationRepository,
    AiDiagnosisRepository? aiDiagnosisRepository,
    super.session,
    super.eventBus,
    super.transitionLog,
  })  : _ticketRepository = ticketRepository ?? FixItTicketRepository(),
        _authRepository = authRepository ?? FixItAuthRepository(),
        _notificationRepository =
            notificationRepository ?? FixItNotificationRepository(),
        _aiDiagnosisRepository =
            aiDiagnosisRepository ?? FixItAiDiagnosisRepository() {
    subscribe<UserLoggedInEvent>((_) => loadTickets());
    subscribe<UserProfileUpdatedEvent>((_) => safeNotify());
    subscribe<TicketCreatedEvent>((_) => refreshFromStore());
    subscribe<TicketUpdatedEvent>((_) => refreshFromStore());
    subscribe<TicketDeletedEvent>((_) => refreshFromStore());
    subscribe<TicketStatusChangedEvent>((_) => refreshFromStore());
    subscribe<SelfServiceSolvedEvent>((_) => safeNotify());
    subscribe<NotificationDispatchedEvent>((_) => safeNotify());
    subscribe<NotificationReadEvent>((_) => safeNotify());
    subscribe<NotificationDeletedEvent>((_) => safeNotify());
    loadTickets();
  }

  UserAccount get activeAccount => _authRepository.activeAccount;
  bool get canCreateReport => activeAccount.role == UserRole.user;
  TicketStatus? get statusFilter => _statusFilter;
  TicketSortStrategy get sortStrategy => _sortStrategy;
  TicketFetchState get fetchState => _fetchState;
  ApiResponse<List<ItTicket>> get ticketsResponse => _ticketsResponse;
  List<ItTicket> get allTickets => _ticketsResponse.data ?? const [];
  int get selfSolvedCount => _aiDiagnosisRepository.selfSolvedCount;
  int get unreadNotificationCount => _notificationRepository
      .getUnreadCountForRole(activeAccount.role.displayName);
  TicketCommandInvoker get commandInvoker => _commandInvoker;
  bool get canUndoDelete => _commandInvoker.canUndo;
  bool get canRedoDelete => _commandInvoker.canRedo;
  int get observerCount => _ticketSubject.observerCount;

  List<TicketSortStrategy> get availableSortStrategies => const [
        SlaUrgencySortStrategy(),
        NewestFirstSortStrategy(),
        LocationOrderSortStrategy(),
      ];

  void addTicketObserver(FixItObserver observer) {
    _ticketSubject.addObserver(observer);
  }

  void removeTicketObserver(FixItObserver observer) {
    _ticketSubject.removeObserver(observer);
  }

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
    final base = _statusFilter == null
        ? allTickets
        : allTickets
            .where((ticket) => ticket.status == _statusFilter)
            .toList();
    return _sortStrategy.sort(base);
  }

  void setStatusFilter(TicketStatus? status) {
    if (_statusFilter != status) {
      _statusFilter = status;
      safeNotify();
    }
  }

  void setSortStrategy(TicketSortStrategy strategy) {
    if (_sortStrategy.id != strategy.id) {
      _sortStrategy = strategy;
      safeNotify();
    }
  }

  Future<void> loadTickets() async {
    final event = _fetchState is TicketFetchIdle
        ? const FetchTicketsRequested()
        : _fetchState is TicketFetchError
            ? const RetryFetchRequested()
            : const RefreshTicketsRequested();
    _dispatchFetch(event);
    _ticketsResponse = ApiResponse.loading();
    safeNotify();
    try {
      final items = await _ticketRepository.fetchTickets();
      _dispatchFetch(FetchTicketsSucceeded(items));
      _ticketsResponse = ApiResponse.completed(items);
      _ticketSubject.notifyObservers(items);
      safeNotify();
    } catch (error) {
      final msg = error.toString();
      _dispatchFetch(FetchTicketsFailed(msg));
      _ticketsResponse = ApiResponse.error(msg);
      safeNotify();
    }
  }

  Future<void> retryLoadTickets() async {
    await loadTickets();
  }

  Future<void> refreshFromStore() async {
    try {
      final items = await _ticketRepository.fetchTickets();
      _fetchState = items.isEmpty
          ? const TicketFetchEmpty()
          : TicketFetchSuccess(items);
      _ticketsResponse = ApiResponse.completed(items);
      _ticketSubject.notifyObservers(items);
      safeNotify();
    } catch (error) {
      final msg = error.toString();
      _fetchState = TicketFetchError(msg);
      _ticketsResponse = ApiResponse.error(msg);
      safeNotify();
    }
  }

  void deleteTicket(ItTicket ticket) {
    final idx = _ticketRepository.indexOfTicket(ticket.id);
    final command = DeleteTicketCommand(
      deletedTicket: ticket,
      previousIndex: idx == -1 ? 0 : idx,
      onDelete: (id) => _ticketRepository.deleteTicket(id),
      onRestore: (index, restored) =>
          _ticketRepository.restoreTicket(index, restored),
    );
    _commandInvoker.executeCommand(command);
    refreshFromStore();
  }

  void undoLastCommand() {
    if (_commandInvoker.undo()) {
      refreshFromStore();
    }
  }

  void redoLastCommand() {
    if (_commandInvoker.redo()) {
      refreshFromStore();
    }
  }

  void _dispatchFetch(TicketFetchEvent event) {
    final next = TicketFetchStateMachine.reduce(_fetchState, event);
    transitionLog.record(
      machineName: 'TicketFetchStateMachine',
      previousState: _fetchState.runtimeType.toString(),
      eventName: event.runtimeType.toString(),
      nextState: next.runtimeType.toString(),
      accepted: _fetchState.runtimeType != next.runtimeType,
    );
    _fetchState = next;
  }

  @override
  void dispose() {
    _ticketSubject.clearObservers();
    super.dispose();
  }
}
