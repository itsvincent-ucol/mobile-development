part of 'widgets.dart';

class AssetTreeTile extends StatelessWidget {
  final IctAssetComponent component;
  final List<ItTicket> tickets;
  final ValueChanged<DeviceAssetLeaf> onSelectDevice;
  final int depth;

  const AssetTreeTile({
    super.key,
    required this.component,
    required this.tickets,
    required this.onSelectDevice,
    this.depth = 0,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = component.countActiveTickets(tickets);
    if (component is LocationGroupNode) {
      final group = component as LocationGroupNode;
      return Card(
        margin: EdgeInsets.only(left: depth * 12.0, bottom: 8),
        child: ExpansionTile(
          initiallyExpanded: depth == 0,
          leading: Icon(
            depth == 0 ? Icons.apartment : Icons.meeting_room_outlined,
          ),
          title: Text(
            group.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(group.subtitle),
          trailing: Chip(
            label: Text('$activeCount aktif'),
          ),
          children: group.children
              .map(
                (child) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AssetTreeTile(
                    component: child,
                    tickets: tickets,
                    onSelectDevice: onSelectDevice,
                    depth: depth + 1,
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    final leaf = component as DeviceAssetLeaf;
    return ListTile(
      leading: Icon(leaf.category.icon),
      title: Text(leaf.name),
      subtitle: Text(leaf.subtitle),
      trailing: Chip(
        label: Text(activeCount > 0 ? '$activeCount tiket' : 'Normal'),
      ),
      onTap: () => onSelectDevice(leaf),
    );
  }
}
