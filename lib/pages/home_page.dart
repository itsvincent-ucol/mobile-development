import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../models/user_account.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/dashboard_metrics_grid.dart';
import '../widgets/live_ticket_sheet.dart';
import '../widgets/role_quick_actions_panel.dart';
import '../widgets/ticket_list_card.dart';
import '../widgets/ticket_status_filter_bar.dart';
import 'account_page.dart';
import 'ai_diagnosis_page.dart';
import 'notifications_page.dart';
import 'report_ticket_page.dart';
import 'template_catalog_page.dart';
import 'ticket_detail_page.dart';

class HomePage extends StatefulWidget {
  final FixItUiFactory uiFactory;
  final VoidCallback onToggleTheme;

  const HomePage({
    super.key,
    required this.uiFactory,
    required this.onToggleTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _viewModel = HomeViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openAccountPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AccountPage(),
      ),
    );
  }

  Future<void> _openNotificationsPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsPage(uiFactory: widget.uiFactory),
      ),
    );
  }

  Future<void> _openAiDiagnosisPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiDiagnosisPage(uiFactory: widget.uiFactory),
      ),
    );
  }

  Future<void> _openReportTicketPage() async {
    final created = await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(uiFactory: widget.uiFactory),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tiket ${created.id} masuk ke antrean sistem.'),
        ),
      );
    }
  }

  Future<void> _openTemplateCatalogPage() async {
    await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => TemplateCatalogPage(uiFactory: widget.uiFactory),
      ),
    );
  }

  Future<void> _openTicketDetail(ItTicket ticket) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailPage(
          ticketId: ticket.id,
          uiFactory: widget.uiFactory,
        ),
      ),
    );
  }

  void _showLiveQueueSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return LiveTicketSheet(
          tickets: _viewModel.allTickets,
          uiFactory: widget.uiFactory,
          onSelectTicket: _openTicketDetail,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final account = _viewModel.activeAccount;
        final urgentOpenTickets = _viewModel.urgentOpenTickets;
        final filteredTickets = _viewModel.filteredTickets;
        final unreadCount = _viewModel.unreadNotificationCount;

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
                tooltip: 'Ganti Tema (${widget.uiFactory.modeName})',
                onPressed: widget.onToggleTheme,
                icon: Icon(
                  widget.uiFactory.isDark ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: _openNotificationsPage,
                icon: Badge(
                  isLabelVisible: unreadCount > 0,
                  label: Text('$unreadCount'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              IconButton(
                tooltip: 'Profil & Logout',
                onPressed: _openAccountPage,
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showLiveQueueSheet,
            icon: const Icon(Icons.list_alt),
            label: Text('Antrean Live (${_viewModel.allTickets.length})'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              if (urgentOpenTickets.isNotEmpty) ...[
                widget.uiFactory.createAlertBanner(
                  title:
                      '${urgentOpenTickets.length} Tiket High Urgency Menunggu',
                  message:
                      '${urgentOpenTickets.first.location}: ${urgentOpenTickets.first.title}',
                  icon: Icons.warning_amber_rounded,
                  isUrgent: true,
                  onTap: () => _openTicketDetail(urgentOpenTickets.first),
                ),
                const SizedBox(height: 12),
              ],
              DashboardMetricsGrid(
                uiFactory: widget.uiFactory,
                openCount: _viewModel.openCount,
                inProgressCount: _viewModel.inProgressCount,
                resolvedCount: _viewModel.resolvedCount,
                selfSolvedCount: _viewModel.selfSolvedCount,
              ),
              const SizedBox(height: 16),
              if (_viewModel.canCreateReport) ...[
                RoleQuickActionsPanel(
                  onOpenAiDiagnosis: _openAiDiagnosisPage,
                  onOpenReportTicket: _openReportTicketPage,
                  onOpenTemplateCatalog: _openTemplateCatalogPage,
                ),
                const SizedBox(height: 18),
              ],
              Text(
                'Daftar Antrean Tiket',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TicketStatusFilterBar(
                selectedStatus: _viewModel.statusFilter,
                onSelectStatus: _viewModel.setStatusFilter,
              ),
              const SizedBox(height: 10),
              if (filteredTickets.isEmpty)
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
                    uiFactory: widget.uiFactory,
                    onTap: () => _openTicketDetail(ticket),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
