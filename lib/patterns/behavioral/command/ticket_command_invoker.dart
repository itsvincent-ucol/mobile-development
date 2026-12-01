import 'ticket_command.dart';

class CommandLogEntry {
  final String actionType;
  final String label;
  final DateTime timestamp;

  const CommandLogEntry({
    required this.actionType,
    required this.label,
    required this.timestamp,
  });
}

class TicketCommandInvoker {
  final List<TicketCommand> _undoStack = [];
  final List<TicketCommand> _redoStack = [];
  final List<CommandLogEntry> _historyLog = [];

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  int get undoCount => _undoStack.length;
  int get redoCount => _redoStack.length;
  List<CommandLogEntry> get historyLog => List<CommandLogEntry>.unmodifiable(_historyLog);

  void executeCommand(TicketCommand command) {
    command.execute();
    _undoStack.add(command);
    _redoStack.clear();
    _historyLog.insert(
      0,
      CommandLogEntry(
        actionType: 'EXECUTE',
        label: command.label,
        timestamp: DateTime.now(),
      ),
    );
  }

  bool undo() {
    if (_undoStack.isEmpty) {
      return false;
    }
    final command = _undoStack.removeLast();
    command.undo();
    _redoStack.add(command);
    _historyLog.insert(
      0,
      CommandLogEntry(
        actionType: 'UNDO',
        label: command.label,
        timestamp: DateTime.now(),
      ),
    );
    return true;
  }

  bool redo() {
    if (_redoStack.isEmpty) {
      return false;
    }
    final command = _redoStack.removeLast();
    command.execute();
    _undoStack.add(command);
    _historyLog.insert(
      0,
      CommandLogEntry(
        actionType: 'REDO',
        label: command.label,
        timestamp: DateTime.now(),
      ),
    );
    return true;
  }

  void clear() {
    _undoStack.clear();
    _redoStack.clear();
    _historyLog.clear();
  }
}
