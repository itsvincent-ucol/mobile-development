import 'package:flutter/material.dart';

import '../models/ticket_enums.dart';

class TicketStatusFilterBar extends StatelessWidget {
  final TicketStatus? selectedStatus;
  final ValueChanged<TicketStatus?> onSelectStatus;

  const TicketStatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('Semua'),
            selected: selectedStatus == null,
            onSelected: (_) => onSelectStatus(null),
          ),
          const SizedBox(width: 8),
          ...TicketStatus.values.map((status) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(status.displayName),
                selected: selectedStatus == status,
                onSelected: (_) => onSelectStatus(status),
              ),
            );
          }),
        ],
      ),
    );
  }
}
