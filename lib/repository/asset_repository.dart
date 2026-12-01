import '../model/ticket_enums.dart';
import '../patterns/structural/composite/device_asset_leaf.dart';
import '../patterns/structural/composite/location_group_node.dart';
import '../patterns/structural/composite/school_asset_tree_factory.dart';

abstract class AssetRepository {
  LocationGroupNode getRootTree();

  void addDeviceToRoom({
    required String roomId,
    required String name,
    required String assetCode,
    required DeviceCategory category,
  });
}

class FixItAssetRepository implements AssetRepository {
  final LocationGroupNode _rootTree = SchoolAssetTreeFactory.createDefaultTree();

  @override
  LocationGroupNode getRootTree() => _rootTree;

  @override
  void addDeviceToRoom({
    required String roomId,
    required String name,
    required String assetCode,
    required DeviceCategory category,
  }) {
    final targetRoom = _findRoom(_rootTree, roomId);
    if (targetRoom == null) {
      return;
    }
    targetRoom.add(
      DeviceAssetLeaf(
        id: 'dev-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        assetCode: assetCode.trim(),
        location: targetRoom.name,
        category: category,
      ),
    );
  }

  LocationGroupNode? _findRoom(LocationGroupNode node, String roomId) {
    if (node.id == roomId) {
      return node;
    }
    for (final child in node.children) {
      if (child is LocationGroupNode) {
        final found = _findRoom(child, roomId);
        if (found != null) {
          return found;
        }
      }
    }
    return null;
  }
}
