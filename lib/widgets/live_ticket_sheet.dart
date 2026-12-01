import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';

class LiveTicketSheet extends StatelessWidget {
  final List<ItTicket> tickets;
  final FixItUiFactory uiFactory;
  final ValueChanged<ItTicket> onSelectTicket;

  const LiveTicketSheet({
    super.key,
    required this.tickets,
    required this.uiFactory,
    required this.onSelectTicket,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bolt),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Antrean Tiket Real-Time (${tickets.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            if (tickets.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Belum ada tiket masuk dalam antrean.'),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: tickets.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Icon(ticket.category.icon, size: 20),
                      ),
                      title: Text(
                        ticket.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${ticket.id} • ${ticket.location} • ${ticket.reporterName}',
                      ),
                      trailing: uiFactory.createStatusBadge(ticket.status),
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTicket(ticket);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
