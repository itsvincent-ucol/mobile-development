import '../../../model/it_ticket.dart';

abstract class FixItObserver {
  void onTicketsChanged(List<ItTicket> tickets);
}
