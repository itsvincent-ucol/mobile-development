import '../models/fixit_event.dart';
import '../models/it_ticket.dart';
import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';
import '../models/user_account.dart';
import '../patterns/builder/standard_ticket_builder.dart';
import '../patterns/builder/ticket_build_director.dart';
import '../patterns/factory_method/concrete_notification_creators.dart';
import '../patterns/factory_method/notification_payload.dart';
import 'base_viewmodel.dart';

class ReportTicketViewModel extends BaseViewModel {
  late DeviceCategory _selectedCategory;
  late TicketUrgency _selectedUrgency;
  late final List<PhotoAttachment> _photos;
  int _photoSequence = 1;

  ReportTicketViewModel({
    DeviceCategory initialCategory = DeviceCategory.projector,
    TicketUrgency initialUrgency = TicketUrgency.medium,
    List<PhotoAttachment> initialPhotos = const [],
    super.session,
    super.eventBus,
  }) {
    _selectedCategory = initialCategory;
    _selectedUrgency = initialUrgency;
    _photos = List<PhotoAttachment>.from(
      initialPhotos.take(StandardTicketBuilder.maxDamagePhotos),
    );
  }

  UserAccount get activeAccount => session.activeAccount;
  DeviceCategory get selectedCategory => _selectedCategory;
  TicketUrgency get selectedUrgency => _selectedUrgency;
  List<PhotoAttachment> get photos => List<PhotoAttachment>.unmodifiable(_photos);

  void selectCategory(DeviceCategory category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      safeNotify();
    }
  }

  void selectUrgency(TicketUrgency urgency) {
    if (_selectedUrgency != urgency) {
      _selectedUrgency = urgency;
      safeNotify();
    }
  }

  bool addPhoto(PhotoSource source) {
    if (_photos.length >= StandardTicketBuilder.maxDamagePhotos) {
      return false;
    }
    final prefix = source == PhotoSource.camera ? 'cam' : 'gal';
    final categorySlug = _selectedCategory.name.toLowerCase();
    _photos.add(
      PhotoAttachment(
        id: 'att-$_photoSequence',
        fileName: '${prefix}_${categorySlug}_$_photoSequence.jpg',
        source: source,
        capturedAt: DateTime.now(),
      ),
    );
    _photoSequence += 1;
    safeNotify();
    return true;
  }

  void removePhoto(String photoId) {
    _photos.removeWhere((item) => item.id == photoId);
    safeNotify();
  }

  ItTicket buildDraftTicket({
    required String title,
    required String location,
    required String description,
    required String reporterPhone,
    String? aiDiagnosisSummary,
  }) {
    final active = session.activeAccount;
    final ticketId = session.nextTicketId();
    final builder = StandardTicketBuilder();
    final director = TicketBuildDirector(builder);

    if (aiDiagnosisSummary != null && aiDiagnosisSummary.isNotEmpty) {
      return director.buildAiEscalatedTicket(
        id: ticketId,
        title: title,
        location: location,
        category: _selectedCategory,
        urgency: _selectedUrgency,
        description: description,
        aiSummary: aiDiagnosisSummary,
        reporterName: active.name,
        reporterEmail: active.email,
        reporterPhone: reporterPhone,
        photos: _photos,
      );
    }

    if (_selectedUrgency == TicketUrgency.high) {
      return director.buildUrgentClassroomTicket(
        id: ticketId,
        title: title,
        location: location,
        category: _selectedCategory,
        description: description,
        reporterName: active.name,
        reporterEmail: active.email,
        reporterPhone: reporterPhone,
        photos: _photos,
      );
    }

    builder
        .reset()
        .setIdentity(id: ticketId)
        .setIssueDetails(
          title: title,
          location: location,
          category: _selectedCategory,
          description: description,
        )
        .setReporter(
          name: active.name,
          email: active.email,
          phone: reporterPhone,
        )
        .setUrgency(_selectedUrgency);

    for (final photo in _photos) {
      builder.addDamagePhoto(photo);
    }
    return builder.build();
  }

  void commitTicket(ItTicket builtTicket) {
    session.addTicket(builtTicket);
    publish(TicketCreatedEvent(builtTicket));

    final notification = builtTicket.urgency == TicketUrgency.high
        ? UrgentAlertCreator().dispatchNotification(
            NotificationPayload(
              id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
              ticketId: builtTicket.id,
              title: 'Tiket High Urgency: ${builtTicket.location}',
              body: '${builtTicket.title} oleh ${builtTicket.reporterName}.',
              targetRoleLabel: 'Admin (Teknisi ICT)',
            ),
          )
        : DueDateReminderCreator().dispatchNotification(
            NotificationPayload(
              id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
              ticketId: builtTicket.id,
              title: 'Tiket Baru ${builtTicket.id}',
              body:
                  '${builtTicket.title} (${builtTicket.urgency.slaDescription}).',
              targetRoleLabel: 'Admin (Teknisi ICT)',
            ),
          );

    session.addNotification(notification);
    publish(NotificationDispatchedEvent(notification));
  }
}
