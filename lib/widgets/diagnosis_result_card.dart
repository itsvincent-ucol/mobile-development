import 'package:flutter/material.dart';

import '../models/diagnosis_guide.dart';
import '../models/ticket_enums.dart';

class DiagnosisResultCard extends StatelessWidget {
  final DiagnosisGuide guide;
  final List<bool> checkedSteps;
  final void Function(int index, bool value) onToggleStep;
  final VoidCallback onMarkResolved;
  final VoidCallback onEscalateToTicket;

  const DiagnosisResultCard({
    super.key,
    required this.guide,
    required this.checkedSteps,
    required this.onToggleStep,
    required this.onMarkResolved,
    required this.onEscalateToTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  guide.suggestedCategory.icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    guide.symptomTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const Chip(
                  label: Text('Respons < 3 dtk'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(guide.summary),
            const Divider(height: 20),
            Text(
              'Panduan Perbaikan Mandiri (3 Langkah)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...List.generate(guide.steps.length, (index) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: checkedSteps[index],
                onChanged: (checked) => onToggleStep(index, checked ?? false),
                title: Text('${index + 1}. ${guide.steps[index]}'),
              );
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onMarkResolved,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Masalah Teratasi'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onEscalateToTicket,
                    icon: const Icon(Icons.assignment_add),
                    label: const Text('Buat Tiket Laporan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
