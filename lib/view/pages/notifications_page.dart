part of 'pages.dart';

class NotificationsPage extends StatelessWidget {
  final FixItUiFactory uiFactory;

  const NotificationsPage({super.key, required this.uiFactory});

  Future<void> _openNotificationTarget(
    BuildContext context,
    NotificationsViewModel viewModel,
    FixItNotification item,
  ) async {
    await viewModel.markAsRead(item.id);
    if (!context.mounted) {
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailPage(
          ticketId: item.ticketId,
          uiFactory: uiFactory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationsViewModel>(
      builder: (context, viewModel, child) {
        final notifications = viewModel.notifications;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifikasi & Pengingat SLA'),
            actions: [
              if (viewModel.unreadCount > 0)
                IconButton(
                  tooltip: 'Tandai Semua Dibaca',
                  onPressed: viewModel.markAllAsRead,
                  icon: const Icon(Icons.done_all),
                ),
              if (notifications.any((n) => n.isRead))
                IconButton(
                  tooltip: 'Bersihkan Yang Dibaca',
                  onPressed: viewModel.clearReadNotifications,
                  icon: const Icon(Icons.cleaning_services_outlined),
                ),
            ],
          ),
          body: notifications.isEmpty
              ? const Center(child: Text('Belum ada notifikasi masuk.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final item = notifications[index];
                    return NotificationTileCard(
                      notification: item,
                      onTap: () =>
                          _openNotificationTarget(context, viewModel, item),
                      onDelete: () => viewModel.deleteNotification(item.id),
                    );
                  },
                ),
        );
      },
    );
  }
}
