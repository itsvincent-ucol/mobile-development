part of 'widgets.dart';

class TemplateItemCard extends StatelessWidget {
  final TicketTemplate template;
  final FixItUiFactory uiFactory;
  final VoidCallback onUseTemplate;
  final VoidCallback? onEditTemplate;
  final VoidCallback? onDeleteTemplate;

  const TemplateItemCard({
    super.key,
    required this.template,
    required this.uiFactory,
    required this.onUseTemplate,
    this.onEditTemplate,
    this.onDeleteTemplate,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onEditTemplate != null)
                  IconButton(
                    tooltip: 'Edit Template',
                    onPressed: onEditTemplate,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (onDeleteTemplate != null)
                  IconButton(
                    tooltip: 'Hapus Template',
                    onPressed: onDeleteTemplate,
                    icon: const Icon(Icons.delete_outline),
                  ),
                const SizedBox(width: 4),
                ElevatedButton.icon(
                  onPressed: onUseTemplate,
                  icon: const Icon(Icons.copy),
                  label: const Text('Gunakan Template'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}