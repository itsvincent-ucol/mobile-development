import '../../../model/it_ticket.dart';
import '../../../model/ticket_enums.dart';
import 'ict_asset_component.dart';

class DeviceAssetLeaf implements IctAssetComponent {
  @override
  final String id;
  @override
  final String name;
  final String assetCode;
  final String location;
  final DeviceCategory category;

  const DeviceAssetLeaf({
    required this.id,
    required this.name,
    required this.assetCode,
    required this.location,
    required this.category,
  });

  @override
  String get subtitle => '$assetCode • $location';

  @override
  bool get isComposite => false;

  @override
  int countTotalDevices() => 1;

  @override
  int countActiveTickets(List<ItTicket> tickets) {
    return tickets.where((ticket) {
      if (ticket.status == TicketStatus.resolved) {
        return false;
      }
      final matchesAsset =
          ticket.assetCode != null && ticket.assetCode == assetCode;
      final matchesLocationAndCategory =
          ticket.location.toLowerCase() == location.toLowerCase() &&
              ticket.category == category;
      return matchesAsset || matchesLocationAndCategory;
    }).length;
  }

  @override
  List<DeviceAssetSnapshot> collectDevices() {
    return [
      DeviceAssetSnapshot(
        assetCode: assetCode,
        name: name,
        location: location,
        category: category,
      ),
    ];
  }
}
