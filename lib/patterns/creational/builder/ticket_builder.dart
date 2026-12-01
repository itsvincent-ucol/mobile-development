import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';
import '../../../model/ticket_message.dart';

abstract class TicketBuilder {
  TicketBuilder reset();

  TicketBuilder setIdentity({
    required String id,
    DateTime? createdAt,
  });

  TicketBuilder setIssueDetails({
    required String title,
    required String location,
    required DeviceCategory category,
    required String description,
    String? assetCode,
  });

  TicketBuilder setReporter({
    required String name,
    required String email,
    required String phone,
  });

  TicketBuilder setUrgency(TicketUrgency urgency);

  TicketBuilder setStatus(TicketStatus status);

  TicketBuilder addDamagePhoto(PhotoAttachment photo);

  TicketBuilder attachAiDiagnosis(String summary);

  TicketBuilder assignTechnician(String technicianName);

  TicketBuilder setResolution({
    required String diagnosisNote,
    required PhotoAttachment proofPhoto,
  });

  TicketBuilder addMessage(TicketMessage message);

  ItTicket build();
}
