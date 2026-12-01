import '../../../model/it_ticket.dart';
import 'fixit_observer.dart';

class TicketSubject {
  final Set<FixItObserver> _observers = {};

  int get observerCount => _observers.length;

  void addObserver(FixItObserver observer) {
    _observers.add(observer);
  }

  void removeObserver(FixItObserver observer) {
    _observers.remove(observer);
  }

  void notifyObservers(List<ItTicket> tickets) {
    for (final observer in List<FixItObserver>.from(_observers)) {
      observer.onTicketsChanged(tickets);
    }
  }

  void clearObservers() {
    _observers.clear();
  }
}
