import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';
import 'ticket_builder.dart';

class TicketBuildDirector {
  final TicketBuilder builder;

  const TicketBuildDirector(this.builder);

  ItTicket buildUrgentClassroomTicket({
    required String id,
    required String title,
    required String location,
    required DeviceCategory category,
    required String description,
    required String reporterName,
    required String reporterEmail,
    required String reporterPhone,
    List<PhotoAttachment> photos = const [],
  }) {
    builder
        .reset()
        .setIdentity(id: id)
        .setIssueDetails(
          title: title,
          location: location,
          category: category,
          description: description,
        )
        .setReporter(
          name: reporterName,
          email: reporterEmail,
          phone: reporterPhone,
        )
        .setUrgency(TicketUrgency.high)
        .setStatus(TicketStatus.open);

    for (final photo in photos) {
      builder.addDamagePhoto(photo);
    }

    return builder.build();
  }

  ItTicket buildAiEscalatedTicket({
    required String id,
    required String title,
    required String location,
    required DeviceCategory category,
    required TicketUrgency urgency,
    required String description,
    required String aiSummary,
    required String reporterName,
    required String reporterEmail,
    required String reporterPhone,
    List<PhotoAttachment> photos = const [],
  }) {
    builder
        .reset()
        .setIdentity(id: id)
        .setIssueDetails(
          title: title,
          location: location,
          category: category,
          description: description,
        )
        .setReporter(
          name: reporterName,
          email: reporterEmail,
          phone: reporterPhone,
        )
        .setUrgency(urgency)
        .setStatus(TicketStatus.open)
        .attachAiDiagnosis(aiSummary);

    for (final photo in photos) {
      builder.addDamagePhoto(photo);
    }

    return builder.build();
  }

  ItTicket buildRoutineTicket({
    required String id,
    required String title,
    required String location,
    required DeviceCategory category,
    required String description,
    required String reporterName,
    required String reporterEmail,
    required String reporterPhone,
  }) {
    return builder
        .reset()
        .setIdentity(id: id)
        .setIssueDetails(
          title: title,
          location: location,
          category: category,
          description: description,
        )
        .setReporter(
          name: reporterName,
          email: reporterEmail,
          phone: reporterPhone,
        )
        .setUrgency(TicketUrgency.low)
        .setStatus(TicketStatus.open)
        .build();
  }
}
