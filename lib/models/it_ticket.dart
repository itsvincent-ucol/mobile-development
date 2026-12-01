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
}
