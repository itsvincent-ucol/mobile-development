import '../models/fixit_event.dart';
import '../models/it_ticket.dart';
import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';
import '../models/ticket_message.dart';
import '../models/user_account.dart';
import '../patterns/factory_method/concrete_notification_creators.dart';
import '../patterns/factory_method/notification_payload.dart';
import 'base_viewmodel.dart';

class TicketDetailViewModel extends BaseViewModel {
  final String ticketId;
  PhotoAttachment? _proofPhoto;

  TicketDetailViewModel({
    required this.ticketId,
    super.session,
    super.eventBus,
  }) {
    subscribe<TicketStatusChangedEvent>((event) {
      if (event.ticketId == ticketId) {
        safeNotify();
      }
    });
    subscribe<TicketMessageSentEvent>((event) {
      if (event.ticketId == ticketId) {
        safeNotify();
      }
    });
  }

  ItTicket? get ticket => session.findTicketById(ticketId);
  UserAccount get activeAccount => session.activeAccount;
  bool get canManageTicket => activeAccount.role == UserRole.admin;
  PhotoAttachment? get proofPhoto => _proofPhoto;

  void takeWorkOrder() {
    final current = ticket;
    if (current == null) {
      return;
    }
    final updated = current.copyWith(
      status: TicketStatus.inProgress,
      assignedTechnician: activeAccount.name,
    );
    session.updateTicket(updated);
    publish(
      TicketStatusChangedEvent(
        ticketId: current.id,
        newStatus: TicketStatus.inProgress,
      ),
    );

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
    session.addNotification(notification);
    publish(NotificationDispatchedEvent(notification));
    safeNotify();
  }

  void attachProofPhoto(PhotoSource source) {
    final prefix = source == PhotoSource.camera ? 'cam_proof' : 'gal_proof';
    _proofPhoto = PhotoAttachment(
      id: 'proof-${DateTime.now().millisecondsSinceEpoch}',
      fileName: '${prefix}_${ticketId.toLowerCase()}.jpg',
      source: source,
      capturedAt: DateTime.now(),
    );
    safeNotify();
  }

  void removeProofPhoto() {
    _proofPhoto = null;
    safeNotify();
  }

  void resolveTicket(String diagnosisNote) {
    final current = ticket;
    final proof = _proofPhoto;
    if (current == null || proof == null) {
      return;
    }

    final updated = current.copyWith(
      status: TicketStatus.resolved,
      assignedTechnician: current.assignedTechnician ?? activeAccount.name,
      diagnosisNote: diagnosisNote.trim(),
      proofPhoto: proof,
    );
    session.updateTicket(updated);
    publish(
      TicketStatusChangedEvent(
        ticketId: current.id,
        newStatus: TicketStatus.resolved,
      ),
    );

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
    session.addNotification(notification);
    publish(NotificationDispatchedEvent(notification));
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
    session.addTicketMessage(current.id, message);
    publish(
      TicketMessageSentEvent(
        ticketId: current.id,
        message: message,
      ),
    );
    safeNotify();
  }
}
