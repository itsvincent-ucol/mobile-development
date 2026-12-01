class NotificationPayload {
  final String id;
  final String ticketId;
  final String title;
  final String body;
  final String targetRoleLabel;

  const NotificationPayload({
    required this.id,
    required this.ticketId,
    required this.title,
    required this.body,
    required this.targetRoleLabel,
  });
}
