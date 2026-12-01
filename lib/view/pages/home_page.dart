part of 'pages.dart';

class HomePage extends StatelessWidget {
  final FixItUiFactory uiFactory;
  final VoidCallback onToggleTheme;

  const HomePage({
    super.key,
    required this.uiFactory,
    required this.onToggleTheme,
  });

  Future<void> _openAccountPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AccountPage()),
    );
  }

  Future<void> _openNotificationsPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsPage(uiFactory: uiFactory),
      ),
    );
  }

  Future<void> _openAiDiagnosisPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiDiagnosisPage(uiFactory: uiFactory),
      ),
    );
  }

  Future<void> _openReportTicketPage(BuildContext context) async {
    final created = await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(uiFactory: uiFactory),
      ),
    );
    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tiket ${created.id} masuk ke antrean sistem.'),
        ),
      );
    }
  }

  Future<void> _openTemplateCatalogPage(BuildContext context) async {
    await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => TemplateCatalogPage(uiFactory: uiFactory),
      ),
    );
  }

  Future<void> _openAssetHierarchyPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssetHierarchyPage(uiFactory: uiFactory),
      ),
    );
  }

  Future<void> _openTicketDetail(BuildContext context, ItTicket ticket) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailPage(
          ticketId: ticket.id,
          uiFactory: uiFactory,
        ),
      ),
    );
  }

  void _showLiveQueueSheet(BuildContext context, HomeViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return LiveTicketSheet(
          tickets: viewModel.allTickets,
          uiFactory: uiFactory,
          onSelectTicket: (ticket) => _openTicketDetail(context, ticket),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, child) {
        final account = viewModel.activeAccount;
        final urgentOpenTickets = viewModel.urgentOpenTickets;
        final filteredTickets = viewModel.filteredTickets;
        final unreadCount = viewModel.unreadNotificationCount;
        final fetchStatus = viewModel.ticketsResponse.status;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FixIT Support'),
                Text(
                  '${account.name} • ${account.role.displayName}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Peta Aset ICT',
                onPressed: () => _openAssetHierarchyPage(context),
                icon: const Icon(Icons.account_tree_outlined),
              ),
              IconButton(
                tooltip: 'Ganti Tema (${uiFactory.modeName})',
                onPressed: onToggleTheme,
                icon: Icon(
                  uiFactory.isDark ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: () => _openNotificationsPage(context),
                icon: Badge(
                  isLabelVisible: unreadCount > 0,
                  label: Text('$unreadCount'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              IconButton(
                tooltip: 'Profil & Logout',
                onPressed: () => _openAccountPage(context),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showLiveQueueSheet(context, viewModel),
            icon: const Icon(Icons.list_alt),
            label: Text('Antrean Live (${viewModel.allTickets.length})'),
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.loadTickets,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                if (urgentOpenTickets.isNotEmpty) ...[
                  uiFactory.createAlertBanner(
                    title:
                        '${urgentOpenTickets.length} Tiket High Urgency Menunggu',
                    message:
                        '${urgentOpenTickets.first.location}: ${urgentOpenTickets.first.title}',
                    icon: Icons.warning_amber_rounded,
                    isUrgent: true,
                    onTap: () =>
                        _openTicketDetail(context, urgentOpenTickets.first),
                  ),
                  const SizedBox(height: 12),
                ],
                DashboardMetricsGrid(
                  uiFactory: uiFactory,
                  openCount: viewModel.openCount,
                  inProgressCount: viewModel.inProgressCount,
                  resolvedCount: viewModel.resolvedCount,
                  selfSolvedCount: viewModel.selfSolvedCount,
                ),
                const SizedBox(height: 16),
                if (viewModel.canCreateReport) ...[
                  RoleQuickActionsPanel(
                    onOpenAiDiagnosis: () => _openAiDiagnosisPage(context),
                    onOpenReportTicket: () => _openReportTicketPage(context),
                    onOpenTemplateCatalog: () =>
                        _openTemplateCatalogPage(context),
                    onOpenAssetHierarchy: () =>
                        _openAssetHierarchyPage(context),
                  ),
                  const SizedBox(height: 18),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daftar Antrean Tiket',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    if (viewModel.canUndoDelete || viewModel.canRedoDelete)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Undo Hapus Tiket',
                            onPressed: viewModel.canUndoDelete
                                ? viewModel.undoLastCommand
                                : null,
                            icon: const Icon(Icons.undo),
                          ),
                          IconButton(
                            tooltip: 'Redo Hapus Tiket',
                            onPressed: viewModel.canRedoDelete
                                ? viewModel.redoLastCommand
                                : null,
                            icon: const Icon(Icons.redo),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TicketStatusFilterBar(
                  selectedStatus: viewModel.statusFilter,
                  onSelectStatus: viewModel.setStatusFilter,
                ),
                const SizedBox(height: 8),
                TicketSortBar(
                  activeStrategy: viewModel.sortStrategy,
                  strategies: viewModel.availableSortStrategies,
                  onSelectStrategy: viewModel.setSortStrategy,
                ),
                const SizedBox(height: 10),
                if (fetchStatus == Status.loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (fetchStatus == Status.error ||
                    viewModel.fetchState is TicketFetchError)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.wifi_off, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            viewModel.ticketsResponse.message ??
                                'Gagal memuat daftar tiket.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: viewModel.retryLoadTickets,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (filteredTickets.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text('Tidak ada tiket pada filter status ini.'),
                      ),
                    ),
                  )
                else
                  ...filteredTickets.map(
                    (ticket) => TicketListCard(
                      ticket: ticket,
                      uiFactory: uiFactory,
                      onTap: () => _openTicketDetail(context, ticket),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
