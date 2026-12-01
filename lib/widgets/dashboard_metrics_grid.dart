import 'package:flutter/material.dart';

import '../patterns/abstract_factory/fixit_ui_factory.dart';

class DashboardMetricsGrid extends StatelessWidget {
  final FixItUiFactory uiFactory;
  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final int selfSolvedCount;

  const DashboardMetricsGrid({
    super.key,
    required this.uiFactory,
    required this.openCount,
    required this.inProgressCount,
    required this.resolvedCount,
    required this.selfSolvedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: uiFactory.createSummaryCard(
                title: 'Tiket Open',
                value: '$openCount',
                icon: Icons.inbox_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: uiFactory.createSummaryCard(
                title: 'In Progress',
                value: '$inProgressCount',
                icon: Icons.build_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: uiFactory.createSummaryCard(
                title: 'Resolved',
                value: '$resolvedCount',
                icon: Icons.task_alt,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: uiFactory.createSummaryCard(
                title: 'AI Mandiri',
                value: '$selfSolvedCount',
                icon: Icons.smart_toy_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
