part of 'widgets.dart';

class CommandHistoryBar extends StatelessWidget {
  final bool canUndo;
  final bool canRedo;
  final List<CommandLogEntry> historyLog;
  final VoidCallback onUndo;
  final VoidCallback onRedo;

  const CommandHistoryBar({
    super.key,
    required this.canUndo,
    required this.canRedo,
    required this.historyLog,
    required this.onUndo,
    required this.onRedo,
  });

  void _showHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat Aksi (Command Log)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                if (historyLog.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Belum ada aksi yang tercatat.'),
                  )
                else
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      itemCount: historyLog.length,
                      itemBuilder: (_, index) {
                        final entry = historyLog[index];
                        return ListTile(
                          dense: true,
                          leading: Chip(
                            label: Text(entry.actionType),
                          ),
                          title: Text(entry.label),
                          trailing: Text(
                            FixItFormatters.formatTime(entry.timestamp),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Undo',
              onPressed: canUndo ? onUndo : null,
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'Redo',
              onPressed: canRedo ? onRedo : null,
              icon: const Icon(Icons.redo),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _showHistorySheet(context),
              icon: const Icon(Icons.history, size: 18),
              label: Text('Log (${historyLog.length})'),
            ),
          ],
        ),
      ),
    );
  }
}
