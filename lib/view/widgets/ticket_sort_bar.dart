part of 'widgets.dart';

class TicketSortBar extends StatelessWidget {
  final TicketSortStrategy activeStrategy;
  final List<TicketSortStrategy> strategies;
  final ValueChanged<TicketSortStrategy> onSelectStrategy;

  const TicketSortBar({
    super.key,
    required this.activeStrategy,
    required this.strategies,
    required this.onSelectStrategy,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Icon(Icons.sort, size: 18),
          const SizedBox(width: 6),
          ...strategies.map(
            (strategy) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(strategy.label),
                selected: activeStrategy.id == strategy.id,
                onSelected: (_) => onSelectStrategy(strategy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
