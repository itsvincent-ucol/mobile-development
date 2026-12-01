import '../model/it_ticket.dart';

sealed class TicketFetchState {
  const TicketFetchState();
}

class TicketFetchIdle extends TicketFetchState {
  const TicketFetchIdle();
}

class TicketFetchLoading extends TicketFetchState {
  const TicketFetchLoading();
}

class TicketFetchSuccess extends TicketFetchState {
  final List<ItTicket> tickets;

  const TicketFetchSuccess(this.tickets);
}

class TicketFetchEmpty extends TicketFetchState {
  const TicketFetchEmpty();
}

class TicketFetchError extends TicketFetchState {
  final String message;

  const TicketFetchError(this.message);
}

sealed class TicketFetchEvent {
  const TicketFetchEvent();
}

class FetchTicketsRequested extends TicketFetchEvent {
  const FetchTicketsRequested();
}

class RefreshTicketsRequested extends TicketFetchEvent {
  const RefreshTicketsRequested();
}

class RetryFetchRequested extends TicketFetchEvent {
  const RetryFetchRequested();
}

class FetchTicketsSucceeded extends TicketFetchEvent {
  final List<ItTicket> tickets;

  const FetchTicketsSucceeded(this.tickets);
}

class FetchTicketsFailed extends TicketFetchEvent {
  final String message;

  const FetchTicketsFailed(this.message);
}

class TicketFetchStateMachine {
  static TicketFetchState reduce(
    TicketFetchState state,
    TicketFetchEvent event,
  ) {
    return switch ((state, event)) {
      (TicketFetchIdle(), FetchTicketsRequested()) =>
        const TicketFetchLoading(),
      (TicketFetchSuccess(), RefreshTicketsRequested()) =>
        const TicketFetchLoading(),
      (TicketFetchEmpty(), RefreshTicketsRequested()) =>
        const TicketFetchLoading(),
      (TicketFetchError(), RetryFetchRequested()) =>
        const TicketFetchLoading(),
      (TicketFetchLoading(), FetchTicketsSucceeded(:final tickets)) =>
        tickets.isEmpty ? const TicketFetchEmpty() : TicketFetchSuccess(tickets),
      (TicketFetchLoading(), FetchTicketsFailed(:final message)) =>
        TicketFetchError(message),
      _ => state,
    };
  }
}
