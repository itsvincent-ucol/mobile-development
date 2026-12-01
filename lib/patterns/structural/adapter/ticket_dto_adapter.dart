import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';

class TicketDtoAdapter {
  ItTicket fromApiDto(Map<String, dynamic> dto) {
    final categoryCode =
        (dto['device_category'] as String? ?? 'computer').toLowerCase();
    final urgencyCode =
        (dto['priority_level'] as String? ?? 'medium').toLowerCase();
    final statusCode =
        (dto['ticket_state'] as String? ?? 'open').toLowerCase();
    final createdAt =
        DateTime.tryParse(dto['created_at'] as String? ?? '') ?? DateTime.now();
    final urgency = _mapUrgency(urgencyCode);
    final rawPhotos = dto['attachments'] as List<dynamic>? ?? const [];

    return ItTicket(
      id: dto['ticket_code'] as String? ?? dto['id'] as String? ?? '',
      title: dto['issue_title'] as String? ?? '',
      location: dto['room_location'] as String? ?? '',
      category: _mapCategory(categoryCode),
      urgency: urgency,
      status: _mapStatus(statusCode),
      description: dto['issue_description'] as String? ?? '',
      reporterName: dto['reporter_name'] as String? ?? '',
      reporterEmail: dto['reporter_email'] as String? ?? '',
      reporterPhone: dto['reporter_phone'] as String? ?? '',
      assetCode: dto['asset_code'] as String?,
      aiDiagnosisSummary: dto['ai_summary'] as String?,
      assignedTechnician: dto['technician_name'] as String?,
      diagnosisNote: dto['resolution_note'] as String?,
      damagePhotos: rawPhotos
          .whereType<Map<String, dynamic>>()
          .map(PhotoAttachment.fromJson)
          .toList(),
      createdAt: createdAt,
      dueAt: DateTime.tryParse(dto['due_at'] as String? ?? '') ??
          createdAt.add(urgency.slaWindow),
    );
  }

  Map<String, dynamic> toApiDto(ItTicket ticket) {
    return {
      'ticket_code': ticket.id,
      'issue_title': ticket.title,
      'room_location': ticket.location,
      'device_category': ticket.category.name,
      'priority_level': ticket.urgency.name,
      'ticket_state': ticket.status.name,
      'issue_description': ticket.description,
      'reporter_name': ticket.reporterName,
      'reporter_email': ticket.reporterEmail,
      'reporter_phone': ticket.reporterPhone,
      'asset_code': ticket.assetCode,
      'ai_summary': ticket.aiDiagnosisSummary,
      'technician_name': ticket.assignedTechnician,
      'resolution_note': ticket.diagnosisNote,
      'attachments': ticket.damagePhotos.map((item) => item.toJson()).toList(),
      'created_at': ticket.createdAt.toIso8601String(),
      'due_at': ticket.dueAt.toIso8601String(),
    };
  }

  DeviceCategory _mapCategory(String code) {
    switch (code) {
      case 'projector':
      case 'proyektor':
        return DeviceCategory.projector;
      case 'networkwifi':
      case 'wifi':
      case 'network':
        return DeviceCategory.networkWifi;
      case 'printer':
        return DeviceCategory.printer;
      case 'audiosmartboard':
      case 'audio':
        return DeviceCategory.audioSmartboard;
      case 'computer':
      default:
        return DeviceCategory.computer;
    }
  }

  TicketUrgency _mapUrgency(String code) {
    switch (code) {
      case 'high':
      case 'urgent':
        return TicketUrgency.high;
      case 'low':
        return TicketUrgency.low;
      case 'medium':
      default:
        return TicketUrgency.medium;
    }
  }

  TicketStatus _mapStatus(String code) {
    switch (code) {
      case 'in_progress':
      case 'inprogress':
        return TicketStatus.inProgress;
      case 'resolved':
      case 'done':
        return TicketStatus.resolved;
      case 'open':
      default:
        return TicketStatus.open;
    }
  }
}
