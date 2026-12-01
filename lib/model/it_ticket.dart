import 'photo_attachment.dart';
import 'ticket_enums.dart';
import 'ticket_message.dart';

class ItTicket {
  final String id;
  final String title;
  final String location;
  final DeviceCategory category;
  final TicketUrgency urgency;
  final TicketStatus status;
  final String description;
  final String reporterName;
  final String reporterEmail;
  final String reporterPhone;
  final String? assetCode;
  final String? aiDiagnosisSummary;
  final String? assignedTechnician;
  final String? diagnosisNote;
  final List<PhotoAttachment> damagePhotos;
  final PhotoAttachment? proofPhoto;
  final List<TicketMessage> messages;
  final DateTime createdAt;
  final DateTime dueAt;

  const ItTicket({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.urgency,
    required this.status,
    required this.description,
    required this.reporterName,
    required this.reporterEmail,
    required this.reporterPhone,
    this.assetCode,
    this.aiDiagnosisSummary,
    this.assignedTechnician,
    this.diagnosisNote,
    this.damagePhotos = const [],
    this.proofPhoto,
    this.messages = const [],
    required this.createdAt,
    required this.dueAt,
  });

  ItTicket copyWith({
    String? id,
    String? title,
    String? location,
    DeviceCategory? category,
    TicketUrgency? urgency,
    TicketStatus? status,
    String? description,
    String? reporterName,
    String? reporterEmail,
    String? reporterPhone,
    String? assetCode,
    String? aiDiagnosisSummary,
    String? assignedTechnician,
    String? diagnosisNote,
    List<PhotoAttachment>? damagePhotos,
    PhotoAttachment? proofPhoto,
    List<TicketMessage>? messages,
    DateTime? createdAt,
    DateTime? dueAt,
  }) {
    return ItTicket(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      description: description ?? this.description,
      reporterName: reporterName ?? this.reporterName,
      reporterEmail: reporterEmail ?? this.reporterEmail,
      reporterPhone: reporterPhone ?? this.reporterPhone,
      assetCode: assetCode ?? this.assetCode,
      aiDiagnosisSummary: aiDiagnosisSummary ?? this.aiDiagnosisSummary,
      assignedTechnician: assignedTechnician ?? this.assignedTechnician,
      diagnosisNote: diagnosisNote ?? this.diagnosisNote,
      damagePhotos: damagePhotos ?? this.damagePhotos,
      proofPhoto: proofPhoto ?? this.proofPhoto,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      dueAt: dueAt ?? this.dueAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'category': category.name,
      'urgency': urgency.name,
      'status': status.name,
      'description': description,
      'reporterName': reporterName,
      'reporterEmail': reporterEmail,
      'reporterPhone': reporterPhone,
      'assetCode': assetCode,
      'aiDiagnosisSummary': aiDiagnosisSummary,
      'assignedTechnician': assignedTechnician,
      'diagnosisNote': diagnosisNote,
      'damagePhotos': damagePhotos.map((item) => item.toJson()).toList(),
      'proofPhoto': proofPhoto?.toJson(),
      'messages': messages.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'dueAt': dueAt.toIso8601String(),
    };
  }

  factory ItTicket.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'computer';
    final urgencyName = json['urgency'] as String? ?? 'medium';
    final statusName = json['status'] as String? ?? 'open';
    final rawPhotos = json['damagePhotos'] as List<dynamic>? ?? const [];
    final rawMessages = json['messages'] as List<dynamic>? ?? const [];
    final rawProof = json['proofPhoto'] as Map<String, dynamic>?;
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    final urgency = TicketUrgency.values.firstWhere(
      (item) => item.name == urgencyName,
      orElse: () => TicketUrgency.medium,
    );
    return ItTicket(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: DeviceCategory.values.firstWhere(
        (item) => item.name == categoryName,
        orElse: () => DeviceCategory.computer,
      ),
      urgency: urgency,
      status: TicketStatus.values.firstWhere(
        (item) => item.name == statusName,
        orElse: () => TicketStatus.open,
      ),
      description: json['description'] as String? ?? '',
      reporterName: json['reporterName'] as String? ?? '',
      reporterEmail: json['reporterEmail'] as String? ?? '',
      reporterPhone: json['reporterPhone'] as String? ?? '',
      assetCode: json['assetCode'] as String?,
      aiDiagnosisSummary: json['aiDiagnosisSummary'] as String?,
      assignedTechnician: json['assignedTechnician'] as String?,
      diagnosisNote: json['diagnosisNote'] as String?,
      damagePhotos: rawPhotos
          .whereType<Map<String, dynamic>>()
          .map(PhotoAttachment.fromJson)
          .toList(),
      proofPhoto:
          rawProof == null ? null : PhotoAttachment.fromJson(rawProof),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(TicketMessage.fromJson)
          .toList(),
      createdAt: created,
      dueAt: DateTime.tryParse(json['dueAt'] as String? ?? '') ??
          created.add(urgency.slaWindow),
    );
  }
}
