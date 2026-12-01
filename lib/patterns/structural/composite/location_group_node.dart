import '../../../model/it_ticket.dart';
import 'ict_asset_component.dart';

class LocationGroupNode implements IctAssetComponent {
  @override
  final String id;
  @override
  final String name;
  final String levelLabel;
  final List<IctAssetComponent> _children = [];

  LocationGroupNode({
    required this.id,
    required this.name,
    required this.levelLabel,
    List<IctAssetComponent> children = const [],
  }) {
    _children.addAll(children);
  }

  List<IctAssetComponent> get children =>
      List<IctAssetComponent>.unmodifiable(_children);

  @override
  String get subtitle => '$levelLabel • ${countTotalDevices()} perangkat';

  @override
  bool get isComposite => true;

  void add(IctAssetComponent component) {
    _children.add(component);
  }

  void removeById(String componentId) {
    _children.removeWhere((item) => item.id == componentId);
  }

  @override
  int countTotalDevices() {
    var total = 0;
    for (final child in _children) {
      total += child.countTotalDevices();
    }
    return total;
  }

  @override
  int countActiveTickets(List<ItTicket> tickets) {
    var total = 0;
    for (final child in _children) {
      total += child.countActiveTickets(tickets);
    }
    return total;
  }

  @override
  List<DeviceAssetSnapshot> collectDevices() {
    final result = <DeviceAssetSnapshot>[];
    for (final child in _children) {
      result.addAll(child.collectDevices());
    }
    return result;
  }
}
