import '../model/fixit_event.dart';
import '../model/it_ticket.dart';
import '../model/ticket_enums.dart';
import '../model/user_account.dart';
import '../patterns/structural/composite/location_group_node.dart';
import '../repository/asset_repository.dart';
import '../repository/auth_repository.dart';
import '../repository/ticket_repository.dart';
import 'base_viewmodel.dart';

class AssetHierarchyViewModel extends BaseViewModel {
  final AssetRepository _assetRepository;
  final TicketRepository _ticketRepository;
  final AuthRepository _authRepository;

  AssetHierarchyViewModel({
    AssetRepository? assetRepository,
    TicketRepository? ticketRepository,
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
  })  : _assetRepository = assetRepository ?? FixItAssetRepository(),
        _ticketRepository = ticketRepository ?? FixItTicketRepository(),
        _authRepository = authRepository ?? FixItAuthRepository() {
    subscribe<TicketCreatedEvent>((_) => safeNotify());
    subscribe<TicketUpdatedEvent>((_) => safeNotify());
    subscribe<TicketDeletedEvent>((_) => safeNotify());
    subscribe<TicketStatusChangedEvent>((_) => safeNotify());
  }

  LocationGroupNode get rootTree => _assetRepository.getRootTree();
  List<ItTicket> get tickets => session.tickets;
  bool get isAdmin => _authRepository.activeAccount.role == UserRole.admin;

  int get totalDevices => rootTree.countTotalDevices();
  int get totalActiveTickets => rootTree.countActiveTickets(tickets);

  void addDevice({
    required String roomId,
    required String name,
    required String assetCode,
    required DeviceCategory category,
  }) {
    _assetRepository.addDeviceToRoom(
      roomId: roomId,
      name: name,
      assetCode: assetCode,
      category: category,
    );
    safeNotify();
  }

  List<ItTicket> ticketsForAsset(String assetCode) {
    return tickets
        .where((ticket) => ticket.assetCode == assetCode)
        .toList();
  }

  ItTicket? latestTicketForAsset(String assetCode) {
    final matching = ticketsForAsset(assetCode);
    return matching.isEmpty ? null : matching.first;
  }

  Future<void> reloadTickets() async {
    await _ticketRepository.fetchTickets();
    safeNotify();
  }
}
