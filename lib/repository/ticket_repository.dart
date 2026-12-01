import '../data/app_exception.dart';
import '../model/fixit_event.dart';
import '../model/it_ticket.dart';
import '../model/ticket_enums.dart';
import '../model/ticket_message.dart';
import '../patterns/creational/singleton/session_manager.dart';

abstract class TicketRepository {
  Stream<List<ItTicket>> watchTickets();

  Stream<ItTicket?> watchTicketById(String ticketId);

  Future<List<ItTicket>> fetchTickets();

  ItTicket? getTicketById(String ticketId);

  String nextTicketId();

  Future<ItTicket> createTicket(ItTicket ticket);

  Future<ItTicket> updateTicket(ItTicket ticket);

  Future<void> deleteTicket(String ticketId);

  Future<void> restoreTicket(int index, ItTicket ticket);

  int indexOfTicket(String ticketId);

  Future<void> addMessage(String ticketId, TicketMessage message);

  Future<void> deleteMessage(String ticketId, String messageId);
}

class FixItTicketRepository implements TicketRepository {
  final FixItSessionManager _session;

  FixItTicketRepository({FixItSessionManager? session})
      : _session = session ?? FixItSessionManager();

  @override
  Stream<List<ItTicket>> watchTickets() {
    return _session.eventBus.stream
        .where((event) =>
            event is TicketCreatedEvent ||
            event is TicketUpdatedEvent ||
            event is TicketDeletedEvent ||
            event is TicketStatusChangedEvent ||
            event is TicketMessageSentEvent ||
            event is TicketMessageDeletedEvent)
        .map((_) => _session.tickets);
  }

  @override
  Stream<ItTicket?> watchTicketById(String ticketId) {
    return watchTickets().map((_) => _session.findTicketById(ticketId));
  }

  @override
  Future<List<ItTicket>> fetchTickets() async {
    if (_session.simulateNetworkError) {
      throw NoInternetException('Simulasi mode offline aktif.');
    }
    return _session.tickets;
  }

  @override
  ItTicket? getTicketById(String ticketId) {
    return _session.findTicketById(ticketId);
  }

  @override
  String nextTicketId() {
    return _session.nextTicketId();
  }

  @override
  Future<ItTicket> createTicket(ItTicket ticket) async {
    _session.addTicket(ticket);
    _session.eventBus.publish(TicketCreatedEvent(ticket));
    return ticket;
  }

  @override
  Future<ItTicket> updateTicket(ItTicket ticket) async {
    final existing = _session.findTicketById(ticket.id);
    _session.updateTicket(ticket);
    _session.eventBus.publish(TicketUpdatedEvent(ticket));
    if (existing != null && existing.status != ticket.status) {
      _session.eventBus.publish(
        TicketStatusChangedEvent(
          ticketId: ticket.id,
          newStatus: ticket.status,
        ),
      );
    }
    return ticket;
  }

  @override
  Future<void> deleteTicket(String ticketId) async {
    _session.deleteTicket(ticketId);
    _session.eventBus.publish(TicketDeletedEvent(ticketId));
  }

  @override
  Future<void> restoreTicket(int index, ItTicket ticket) async {
    _session.insertTicketAt(index, ticket);
    _session.eventBus.publish(TicketCreatedEvent(ticket));
  }

  @override
  int indexOfTicket(String ticketId) {
    return _session.indexOfTicket(ticketId);
  }

  @override
  Future<void> addMessage(String ticketId, TicketMessage message) async {
    _session.addTicketMessage(ticketId, message);
    _session.eventBus.publish(
      TicketMessageSentEvent(ticketId: ticketId, message: message),
    );
  }

  @override
  Future<void> deleteMessage(String ticketId, String messageId) async {
    _session.deleteTicketMessage(ticketId, messageId);
    _session.eventBus.publish(
      TicketMessageDeletedEvent(ticketId: ticketId, messageId: messageId),
    );
  }
}

class CachingTicketRepositoryDecorator implements TicketRepository {
  final TicketRepository _inner;
  List<ItTicket>? _cachedTickets;

  CachingTicketRepositoryDecorator(this._inner);

  @override
  Stream<List<ItTicket>> watchTickets() => _inner.watchTickets();

  @override
  Stream<ItTicket?> watchTicketById(String ticketId) =>
      _inner.watchTicketById(ticketId);

  @override
  Future<List<ItTicket>> fetchTickets() async {
    if (_cachedTickets != null) {
      return _cachedTickets!;
    }
    final tickets = await _inner.fetchTickets();
    _cachedTickets = tickets;
    return tickets;
  }

  void invalidateCache() {
    _cachedTickets = null;
  }

  @override
  ItTicket? getTicketById(String ticketId) => _inner.getTicketById(ticketId);

  @override
  String nextTicketId() => _inner.nextTicketId();

  @override
  Future<ItTicket> createTicket(ItTicket ticket) async {
    invalidateCache();
    return _inner.createTicket(ticket);
  }

  @override
  Future<ItTicket> updateTicket(ItTicket ticket) async {
    invalidateCache();
    return _inner.updateTicket(ticket);
  }

  @override
  Future<void> deleteTicket(String ticketId) async {
    invalidateCache();
    return _inner.deleteTicket(ticketId);
  }

  @override
  Future<void> restoreTicket(int index, ItTicket ticket) async {
    invalidateCache();
    return _inner.restoreTicket(index, ticket);
  }

  @override
  int indexOfTicket(String ticketId) => _inner.indexOfTicket(ticketId);

  @override
  Future<void> addMessage(String ticketId, TicketMessage message) async {
    invalidateCache();
    return _inner.addMessage(ticketId, message);
  }

  @override
  Future<void> deleteMessage(String ticketId, String messageId) async {
    invalidateCache();
    return _inner.deleteMessage(ticketId, messageId);
  }

  TicketStatus? cachedStatusFor(String ticketId) {
    final list = _cachedTickets;
    if (list == null) {
      return null;
    }
    for (final ticket in list) {
      if (ticket.id == ticketId) {
        return ticket.status;
      }
    }
    return null;
  }
}
