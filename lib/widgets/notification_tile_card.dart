import 'package:flutter/material.dart';

import '../patterns/factory_method/fixit_notification.dart';

class NotificationTileCard extends StatelessWidget {
  final FixItNotification notification;
  final VoidCallback onTap;

  const NotificationTileCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            notification.isHighPriority
                ? Icons.notifications_active
                : Icons.notifications_none,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                style: TextStyle(
                  fontWeight:
                      notification.isRead ? FontWeight.normal : FontWeight.bold,
                ),
              ),
            ),
            if (!notification.isRead)
              const Icon(Icons.circle, size: 10, color: Colors.red),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.body),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(notification.categoryLabel),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.volume_up, size: 14),
                  label: Text(
                    notification.isHighPriority
                        ? 'Nada Khusus Urgent'
                        : 'Nada Standar',
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
