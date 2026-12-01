import '../../../model/it_ticket.dart';

abstract class TicketSortStrategy {
  String get id;
  String get label;

  List<ItTicket> sort(List<ItTicket> tickets);
}

class SlaUrgencySortStrategy implements TicketSortStrategy {
  const SlaUrgencySortStrategy();

  @override
  String get id => 'sla_urgency';

  @override
  String get label => 'Prioritas SLA';

  @override
  List<ItTicket> sort(List<ItTicket> tickets) {
    final sorted = List<ItTicket>.from(tickets);
    sorted.sort((a, b) {
      final resolvedCompare =
          (a.status.index == 2 ? 1 : 0).compareTo(b.status.index == 2 ? 1 : 0);
      if (resolvedCompare != 0) {
        return resolvedCompare;
      }
      final urgencyCompare = b.urgency.index.compareTo(a.urgency.index);
      if (urgencyCompare != 0) {
        return urgencyCompare;
      }
      return a.dueAt.compareTo(b.dueAt);
    });
    return sorted;
  }
}

class NewestFirstSortStrategy implements TicketSortStrategy {
  const NewestFirstSortStrategy();

  @override
  String get id => 'newest';

  @override
  String get label => 'Terbaru';

  @override
  List<ItTicket> sort(List<ItTicket> tickets) {
    final sorted = List<ItTicket>.from(tickets);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }
}

class LocationOrderSortStrategy implements TicketSortStrategy {
  const LocationOrderSortStrategy();

  @override
  String get id => 'location';

  @override
  String get label => 'Rute Lokasi';

  @override
  List<ItTicket> sort(List<ItTicket> tickets) {
    final sorted = List<ItTicket>.from(tickets);
    sorted.sort((a, b) {
      final locationCompare =
          a.location.toLowerCase().compareTo(b.location.toLowerCase());
      if (locationCompare != 0) {
        return locationCompare;
      }
      return b.urgency.index.compareTo(a.urgency.index);
    });
    return sorted;
  }
}
