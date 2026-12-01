part of 'pages.dart';

class AssetHierarchyPage extends StatelessWidget {
  final FixItUiFactory uiFactory;

  const AssetHierarchyPage({
    super.key,
    required this.uiFactory,
  });

  Future<void> _onSelectDevice(
    BuildContext context,
    AssetHierarchyViewModel viewModel,
    DeviceAssetLeaf device,
  ) async {
    final existing = viewModel.latestTicketForAsset(device.assetCode);
    if (existing != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TicketDetailPage(
            ticketId: existing.id,
            uiFactory: uiFactory,
          ),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(
          uiFactory: uiFactory,
          initialTitle: 'Kendala ${device.name}',
          initialLocation: device.location,
          initialAssetCode: device.assetCode,
          initialCategory: device.category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AssetHierarchyViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Peta Lokasi & Perangkat ICT'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              uiFactory.createAlertBanner(
                title:
                    '${viewModel.totalDevices} Perangkat • ${viewModel.totalActiveTickets} Tiket Aktif',
                message:
                    'Ketuk perangkat untuk melihat tiket aktif atau langsung membuat laporan kerusakan baru.',
                icon: Icons.account_tree_outlined,
                isUrgent: false,
              ),
              const SizedBox(height: 12),
              AssetTreeTile(
                component: viewModel.rootTree,
                tickets: viewModel.tickets,
                onSelectDevice: (leaf) =>
                    _onSelectDevice(context, viewModel, leaf),
              ),
            ],
          ),
        );
      },
    );
  }
}
