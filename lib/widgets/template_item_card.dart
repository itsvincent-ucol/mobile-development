import 'package:flutter/material.dart';

import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../patterns/prototype/ticket_template.dart';

class TemplateItemCard extends StatelessWidget {
  final TicketTemplate template;
  final FixItUiFactory uiFactory;
  final VoidCallback onUseTemplate;

  const TemplateItemCard({
    super.key,
    required this.template,
    required this.uiFactory,
    required this.onUseTemplate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  template.category.icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    template.templateName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                uiFactory.createUrgencyBadge(template.urgency),
              ],
            ),
            const SizedBox(height: 6),
            Text('Lokasi default: ${template.defaultLocation}'),
            const SizedBox(height: 4),
            Text(template.defaultDescription),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onUseTemplate,
                icon: const Icon(Icons.copy),
                label: const Text('Gunakan Template'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
