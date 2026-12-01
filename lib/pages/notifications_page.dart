import 'package:flutter/material.dart';

import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../patterns/factory_method/fixit_notification.dart';
import '../viewmodels/notifications_viewmodel.dart';
import '../widgets/notification_tile_card.dart';
import 'ticket_detail_page.dart';

class NotificationsPage extends StatefulWidget {
  final FixItUiFactory uiFactory;

  const NotificationsPage({super.key, required this.uiFactory});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _viewModel = NotificationsViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openNotificationTarget(FixItNotification item) async {
    _viewModel.markAsRead(item.id);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailPage(
          ticketId: item.ticketId,
          uiFactory: widget.uiFactory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final notifications = _viewModel.notifications;

        return Scaffold(
          appBar: AppBar(title: const Text('Notifikasi & Pengingat SLA')),
          body: notifications.isEmpty
              ? const Center(child: Text('Belum ada notifikasi masuk.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final item = notifications[index];
                    return NotificationTileCard(
                      notification: item,
                      onTap: () => _openNotificationTarget(item),
                    );
                  },
                ),
        );
      },
    );
  }
}
