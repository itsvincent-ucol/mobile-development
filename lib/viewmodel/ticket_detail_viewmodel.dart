import 'dart:async';

import '../data/response/api_response.dart';
import '../model/fixit_event.dart';
import '../model/it_ticket.dart';
import '../model/photo_attachment.dart';
import '../model/ticket_enums.dart';
import '../model/ticket_message.dart';
import '../model/user_account.dart';
import '../patterns/creational/factory_method/concrete_notification_creators.dart';
import '../patterns/creational/factory_method/notification_payload.dart';
import '../repository/auth_repository.dart';
import '../repository/notification_repository.dart';
import '../repository/ticket_repository.dart';
import '../state_machine/photo_upload_state_machine.dart';
import '../state_machine/ticket_lifecycle_state_machine.dart';
import 'base_viewmodel.dart';

class TicketDetailViewModel extends BaseViewModel {
  final String ticketId;
  final TicketRepository _ticketRepository;
  final NotificationRepository _notificationRepository;
  final AuthRepository _authRepository;

  PhotoAttachment? _proofPhoto;
  PhotoUploadState _uploadState = const PhotoUploadIdle();
  Timer? _uploadTimer;

  TicketDetailViewModel({
    required this.ticketId,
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
    subscribe<TicketStatusChangedEvent>((event) {
      if (event.ticketId == ticketId) {
        safeNotify();
      }
    });
    subscribe<TicketUpdatedEvent>((event) {
      if (event.ticket.id == ticketId) {
        safeNotify();
      }
    });
    subscribe<TicketMessageSentEvent>((event) {
      if (event.ticketId == ticketId) {
        safeNotify();
      }
    });
    subscribe<TicketMessageDeletedEvent>((event) {
      if (event.ticketId == ticketId) {
        safeNotify();
      }
    });
  }

  ItTicket? get ticket => _ticketRepository.getTicketById(ticketId);
  ApiResponse<ItTicket> get ticketResponse {
    final current = ticket;
    if (current == null) {
      return ApiResponse.error('Tiket tidak ditemukan.');
    }
    return ApiResponse.completed(current);
  }

  UserAccount get activeAccount => _authRepository.activeAccount;
  bool get canManageTicket => activeAccount.role == UserRole.admin;
  bool get canEditTicket =>
      ticket != null && ticket!.status == TicketStatus.open;
  PhotoAttachment? get proofPhoto => _proofPhoto;
  PhotoUploadState get uploadState => _uploadState;

  void takeWorkOrder() {
    final current = ticket;
    if (current == null) {
      return;
    }
    final nextStatus = TicketLifecycleStateMachine.reduce(
      current.status,
      TakeWorkOrderEvent(activeAccount.role),
    );
    transitionLog.record(
      machineName: 'TicketLifecycleStateMachine',
      previousState: current.status.name,
      eventName: 'TakeWorkOrderEvent',
      nextState: nextStatus.name,
      accepted: nextStatus != current.status,
    );
    if (nextStatus == current.status) {
      return;
    }

    final updated = current.copyWith(
      status: nextStatus,
      assignedTechnician: activeAccount.name,
    );
    _ticketRepository.updateTicket(updated);

    final notification = StatusUpdateCreator().dispatchNotification(
      NotificationPayload(
        id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
        ticketId: current.id,
        title: 'Tiket ${current.id} Diproses',
        body:
            '${activeAccount.name} sedang menangani kendala di ${current.location}.',
        targetRoleLabel: 'User (Guru / Staf)',
      ),
    );
    _notificationRepository.dispatchNotification(notification);
    safeNotify();
  }

  void attachProofPhoto(PhotoSource source) {
    final prefix = source == PhotoSource.camera ? 'cam_proof' : 'gal_proof';
    final photo = PhotoAttachment(
      id: 'proof-${DateTime.now().millisecondsSinceEpoch}',
      fileName: '${prefix}_${ticketId.toLowerCase()}.jpg',
      source: source,
      capturedAt: DateTime.now(),
      mimeType: 'image/jpeg',
    );
    _proofPhoto = photo;
    _uploadState = PhotoUploadCompleted(photo);
    safeNotify();
  }

  void startSimulatedProofUpload(PhotoSource source) {
    _uploadTimer?.cancel();
    _dispatchUpload(const PickPhotoRequested(currentCount: 0, maxCount: 1));
    _dispatchUpload(PhotoSelected(source));
    var progress = 25;
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (isDisposed || _uploadState is! PhotoUploading) {
        timer.cancel();
        return;
      }
      progress += 25;
      if (progress < 100) {
        _dispatchUpload(UploadProgressUpdated(progress));
      } else {
        timer.cancel();
        final prefix = source == PhotoSource.camera ? 'cam_proof' : 'gal_proof';
        final photo = PhotoAttachment(
          id: 'proof-${DateTime.now().millisecondsSinceEpoch}',
          fileName: '${prefix}_${ticketId.toLowerCase()}.jpg',
          source: source,
          capturedAt: DateTime.now(),
          mimeType: 'image/jpeg',
        );
        _proofPhoto = photo;
        _dispatchUpload(UploadSucceeded(photo));
      }
    });
  }

  void cancelProofUpload() {
    _uploadTimer?.cancel();
    _dispatchUpload(const CancelUploadRequested());
  }

  void removeProofPhoto() {
    _uploadTimer?.cancel();
    _proofPhoto = null;
    _uploadState = const PhotoUploadIdle();
    safeNotify();
  }

  void resolveTicket(String diagnosisNote) {
    final current = ticket;
    final proof = _proofPhoto;
    if (current == null) {
      return;
    }
    final nextStatus = TicketLifecycleStateMachine.reduce(
      current.status,
      ResolveTicketEvent(
        actorRole: activeAccount.role,
        proofPhoto: proof,
        diagnosisNote: diagnosisNote,
      ),
    );
    transitionLog.record(
      machineName: 'TicketLifecycleStateMachine',
      previousState: current.status.name,
      eventName: 'ResolveTicketEvent',
      nextState: nextStatus.name,
      accepted: nextStatus != current.status,
    );
    if (nextStatus == current.status || proof == null) {
      return;
    }

    final updated = current.copyWith(
      status: nextStatus,
      assignedTechnician: current.assignedTechnician ?? activeAccount.name,
      diagnosisNote: diagnosisNote.trim(),
      proofPhoto: proof,
    );
    _ticketRepository.updateTicket(updated);

    final notification = StatusUpdateCreator().dispatchNotification(
      NotificationPayload(
        id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
        ticketId: current.id,
        title: 'Tiket ${current.id} Selesai (Resolved)',
        body:
            '${activeAccount.name} mengunggah bukti perbaikan: ${proof.fileName}.',
        targetRoleLabel: 'User (Guru / Staf)',
      ),
    );
    _notificationRepository.dispatchNotification(notification);
    safeNotify();
  }

  void sendMessage(String content) {
    final current = ticket;
    if (current == null || content.trim().isEmpty) {
      return;
    }
    final message = TicketMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      senderName: activeAccount.name,
      senderRoleLabel: activeAccount.role.shortLabel,
      content: content.trim(),
      sentAt: DateTime.now(),
    );
    _ticketRepository.addMessage(current.id, message);
    safeNotify();
  }

  void deleteMessage(String messageId) {
    final current = ticket;
    if (current == null) {
      return;
    }
    _ticketRepository.deleteMessage(current.id, messageId);
    safeNotify();
  }

  void deleteCurrentTicket() {
    _ticketRepository.deleteTicket(ticketId);
  }

  void _dispatchUpload(PhotoUploadEvent event) {
    _uploadState = PhotoUploadStateMachine.reduce(_uploadState, event);
    safeNotify();
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    super.dispose();
  }
}
