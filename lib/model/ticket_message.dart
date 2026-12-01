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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderName': senderName,
      'senderRoleLabel': senderRoleLabel,
      'content': content,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory TicketMessage.fromJson(Map<String, dynamic> json) {
    return TicketMessage(
      id: json['id'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      senderRoleLabel: json['senderRoleLabel'] as String? ?? 'User',
      content: json['content'] as String? ?? '',
      sentAt:
          DateTime.tryParse(json['sentAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
