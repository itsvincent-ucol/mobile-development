part of 'widgets.dart';

class RoleQuickActionsPanel extends StatelessWidget {
  final VoidCallback onOpenAiDiagnosis;
  final VoidCallback onOpenReportTicket;
  final VoidCallback onOpenTemplateCatalog;
  final VoidCallback? onOpenAssetHierarchy;

  const RoleQuickActionsPanel({
    super.key,
    required this.onOpenAiDiagnosis,
    required this.onOpenReportTicket,
    required this.onOpenTemplateCatalog,
    this.onOpenAssetHierarchy,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onOpenAiDiagnosis,
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text('AI Diagnosis'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onOpenReportTicket,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Buat Tiket'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onOpenTemplateCatalog,
            icon: const Icon(Icons.copy_all_outlined),
            label: const Text('Gunakan Template Tiket Berulang'),
          ),
        ),
        if (onOpenAssetHierarchy != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onOpenAssetHierarchy,
              icon: const Icon(Icons.account_tree_outlined),
              label: const Text('Peta Lokasi & Perangkat ICT'),
            ),
          ),
        ],
      ],
    );
  }
}