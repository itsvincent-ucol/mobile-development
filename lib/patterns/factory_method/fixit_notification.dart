abstract class FixItNotification {
  final String id;
  final String ticketId;
  final String title;
  final String body;
  final String targetRoleLabel;
  final DateTime createdAt;
  bool isRead;

  FixItNotification({
    required this.id,
    required this.ticketId,
    required this.title,
    required this.body,
    required this.targetRoleLabel,
    required this.createdAt,
    this.isRead = false,
  });

  String get channelName;
  String get soundProfile;
  bool get isHighPriority;
  String get categoryLabel;

  String summaryLabel() {
    return '[$categoryLabel] $title - $body';
  }
}
