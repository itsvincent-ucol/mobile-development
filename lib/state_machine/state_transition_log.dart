class StateTransitionEntry {
  final String machineName;
  final String previousState;
  final String eventName;
  final String nextState;
  final bool accepted;
  final DateTime timestamp;

  const StateTransitionEntry({
    required this.machineName,
    required this.previousState,
    required this.eventName,
    required this.nextState,
    required this.accepted,
    required this.timestamp,
  });
}

class StateTransitionLog {
  final List<StateTransitionEntry> _entries = [];

  List<StateTransitionEntry> get entries => List<StateTransitionEntry>.unmodifiable(_entries);

  void record({
    required String machineName,
    required String previousState,
    required String eventName,
    required String nextState,
    required bool accepted,
  }) {
    _entries.insert(
      0,
      StateTransitionEntry(
        machineName: machineName,
        previousState: previousState,
        eventName: eventName,
        nextState: nextState,
        accepted: accepted,
        timestamp: DateTime.now(),
      ),
    );
  }

  void clear() {
    _entries.clear();
  }
}
