import '../../../model/it_ticket.dart';
import '../../../model/ticket_enums.dart';

abstract class IctAssetComponent {
  String get id;
  String get name;
  String get subtitle;
  bool get isComposite;

  int countTotalDevices();

  int countActiveTickets(List<ItTicket> tickets);

  List<DeviceAssetSnapshot> collectDevices();
}

class DeviceAssetSnapshot {
  final String assetCode;
  final String name;
  final String location;
  final DeviceCategory category;

  const DeviceAssetSnapshot({
    required this.assetCode,
    required this.name,
    required this.location,
    required this.category,
  });
}
