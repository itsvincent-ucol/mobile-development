import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';

class TicketListCard extends StatelessWidget {
  final ItTicket ticket;
  final FixItUiFactory uiFactory;
  final VoidCallback onTap;

  const TicketListCard({
    super.key,
    required this.ticket,
    required this.uiFactory,
    required this.onTap,
  });

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    ticket.category.icon,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${ticket.id} - ${ticket.location}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  uiFactory.createUrgencyBadge(ticket.urgency),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                ticket.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  uiFactory.createStatusBadge(ticket.status),
                  const SizedBox(width: 8),
                  if (ticket.damagePhotos.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library, size: 15),
                        const SizedBox(width: 4),
                        Text(
                          '${ticket.damagePhotos.length}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  const Spacer(),
                  Text(
                    'Due ${_formatTime(ticket.dueAt)}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
