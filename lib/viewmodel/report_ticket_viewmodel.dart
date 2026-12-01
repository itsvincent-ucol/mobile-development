import 'dart:async';

import '../model/it_ticket.dart';
import '../model/photo_attachment.dart';
import '../model/ticket_enums.dart';
import '../model/user_account.dart';
import '../patterns/behavioral/command/concrete_ticket_commands.dart';
import '../patterns/behavioral/command/ticket_command_invoker.dart';
import '../patterns/creational/builder/standard_ticket_builder.dart';
import '../patterns/creational/builder/ticket_build_director.dart';
import '../patterns/creational/factory_method/concrete_notification_creators.dart';
import '../patterns/creational/factory_method/notification_payload.dart';
import '../repository/auth_repository.dart';
import '../repository/notification_repository.dart';
import '../repository/ticket_repository.dart';
import '../state_machine/photo_upload_state_machine.dart';
import 'base_viewmodel.dart';

class ReportTicketViewModel extends BaseViewModel {
  final TicketRepository _ticketRepository;
  final NotificationRepository _notificationRepository;
  final AuthRepository _authRepository;
  final TicketCommandInvoker _commandInvoker = TicketCommandInvoker();
  final ItTicket? editingTicket;

  late DeviceCategory _selectedCategory;
  late TicketUrgency _selectedUrgency;
  late final List<PhotoAttachment> _photos;
  int _photoSequence = 1;
  PhotoUploadState _uploadState = const PhotoUploadIdle();
  Timer? _uploadTimer;

  ReportTicketViewModel({
    this.editingTicket,
    DeviceCategory initialCategory = DeviceCategory.projector,
    TicketUrgency initialUrgency = TicketUrgency.medium,
    List<PhotoAttachment> initialPhotos = const [],
    TicketRepository? ticketRepository,
    NotificationRepository? notificationRepository,
    AuthRepository? authRepository,
    super.session,
    super.eventBus,
    super.transitionLog,
  })  : _ticketRepository = ticketRepository ?? FixItTicketRepository(),
        _notificationRepository =
            notificationRepository ?? FixItNotificationRepository(),
        _authRepository = authRepository ?? FixItAuthRepository() {
    _selectedCategory = editingTicket?.category ?? initialCategory;
    _selectedUrgency = editingTicket?.urgency ?? initialUrgency;
    final seedPhotos = editingTicket?.damagePhotos ?? initialPhotos;
    _photos = List<PhotoAttachment>.from(
      seedPhotos.take(StandardTicketBuilder.maxDamagePhotos),
    );
    _photoSequence = _photos.length + 1;
  }

  bool get isEditMode => editingTicket != null;
  UserAccount get activeAccount => _authRepository.activeAccount;
  DeviceCategory get selectedCategory => _selectedCategory;
  TicketUrgency get selectedUrgency => _selectedUrgency;
  List<PhotoAttachment> get photos => List<PhotoAttachment>.unmodifiable(_photos);
  PhotoUploadState get uploadState => _uploadState;
  TicketCommandInvoker get commandInvoker => _commandInvoker;
  bool get canUndo => _commandInvoker.canUndo;
  bool get canRedo => _commandInvoker.canRedo;

  void selectCategory(DeviceCategory category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      safeNotify();
    }
  }

  void selectUrgency(TicketUrgency urgency) {
    if (_selectedUrgency != urgency) {
      final command = ChangeUrgencyCommand(
        previousUrgency: _selectedUrgency,
        nextUrgency: urgency,
        applyUrgency: (value) {
          _selectedUrgency = value;
        },
      );
      _commandInvoker.executeCommand(command);
      safeNotify();
    }
  }

  bool addPhoto(PhotoSource source) {
    if (_photos.length >= StandardTicketBuilder.maxDamagePhotos) {
      return false;
    }
    final prefix = source == PhotoSource.camera ? 'cam' : 'gal';
    final categorySlug = _selectedCategory.name.toLowerCase();
    final photo = PhotoAttachment(
      id: 'att-$_photoSequence',
      fileName: '${prefix}_${categorySlug}_$_photoSequence.jpg',
      source: source,
      capturedAt: DateTime.now(),
      mimeType: 'image/jpeg',
    );
    _photoSequence += 1;
    _commandInvoker.executeCommand(
      AddDamagePhotoCommand(targetList: _photos, photo: photo),
    );
    safeNotify();
    return true;
  }

  void startSimulatedPhotoUpload(PhotoSource source) {
    if (_photos.length >= StandardTicketBuilder.maxDamagePhotos) {
      return;
    }
    _uploadTimer?.cancel();
    _dispatchUpload(
      PickPhotoRequested(
        currentCount: _photos.length,
        maxCount: StandardTicketBuilder.maxDamagePhotos,
      ),
    );
    _dispatchUpload(PhotoSelected(source));
    var progress = 25;
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 110), (timer) {
      if (isDisposed || _uploadState is! PhotoUploading) {
        timer.cancel();
        return;
      }
      progress += 25;
      if (progress < 100) {
        _dispatchUpload(UploadProgressUpdated(progress));
      } else {
        timer.cancel();
        final prefix = source == PhotoSource.camera ? 'cam' : 'gal';
        final categorySlug = _selectedCategory.name.toLowerCase();
        final photo = PhotoAttachment(
          id: 'att-$_photoSequence',
          fileName: '${prefix}_${categorySlug}_$_photoSequence.jpg',
          source: source,
          capturedAt: DateTime.now(),
          mimeType: 'image/jpeg',
        );
        _photoSequence += 1;
        _commandInvoker.executeCommand(
          AddDamagePhotoCommand(targetList: _photos, photo: photo),
        );
        _dispatchUpload(UploadSucceeded(photo));
      }
    });
  }

  void cancelPhotoUpload() {
    _uploadTimer?.cancel();
    _dispatchUpload(const CancelUploadRequested());
  }

  void resetPhotoUpload() {
    _uploadTimer?.cancel();
    _dispatchUpload(const ResetUploadRequested());
  }

  void removePhoto(String photoId) {
    final target = _photos.where((item) => item.id == photoId).toList();
    if (target.isEmpty) {
      return;
    }
    _commandInvoker.executeCommand(
      RemoveDamagePhotoCommand(targetList: _photos, photo: target.first),
    );
    safeNotify();
  }

  void undo() {
    if (_commandInvoker.undo()) {
      safeNotify();
    }
  }

  void redo() {
    if (_commandInvoker.redo()) {
      safeNotify();
    }
  }

  ItTicket buildDraftTicket({
    required String title,
    required String location,
    required String description,
    required String reporterPhone,
    String? assetCode,
    String? aiDiagnosisSummary,
  }) {
    if (editingTicket != null) {
      final base = editingTicket!;
      return base.copyWith(
        title: title.trim(),
        location: location.trim(),
        category: _selectedCategory,
        urgency: _selectedUrgency,
        description: description.trim(),
        reporterPhone: reporterPhone.trim(),
        assetCode: assetCode?.trim().isEmpty == true ? null : assetCode?.trim(),
        damagePhotos: List<PhotoAttachment>.unmodifiable(_photos),
        dueAt: base.createdAt.add(_selectedUrgency.slaWindow),
      );
    }

    final active = _authRepository.activeAccount;
    final ticketId = _ticketRepository.nextTicketId();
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
          assetCode: assetCode,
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
    if (editingTicket != null) {
      _ticketRepository.updateTicket(builtTicket);
      return;
    }

    _ticketRepository.createTicket(builtTicket);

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

    _notificationRepository.dispatchNotification(notification);
  }

  void _dispatchUpload(PhotoUploadEvent event) {
    final next = PhotoUploadStateMachine.reduce(_uploadState, event);
    transitionLog.record(
      machineName: 'PhotoUploadStateMachine',
      previousState: _uploadState.runtimeType.toString(),
      eventName: event.runtimeType.toString(),
      nextState: next.runtimeType.toString(),
      accepted: _uploadState.runtimeType != next.runtimeType,
    );
    _uploadState = next;
    safeNotify();
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    super.dispose();
  }
}
