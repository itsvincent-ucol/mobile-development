class TicketMessage {
  final String id;
  final String senderName;
  final String senderRoleLabel;
  final String content;
  final DateTime sentAt;

  const TicketMessage({
    required this.id,
    required this.senderName,
    required this.senderRoleLabel,
    required this.content,
    required this.sentAt,
  });
}
