abstract class TicketCommand {
  String get label;

  void execute();

  void undo();
}
