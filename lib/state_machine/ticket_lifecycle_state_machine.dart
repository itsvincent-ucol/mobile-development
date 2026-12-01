import '../model/photo_attachment.dart';
import '../model/ticket_enums.dart';
import '../model/user_account.dart';

sealed class TicketLifecycleEvent {
  const TicketLifecycleEvent();
}

class TakeWorkOrderEvent extends TicketLifecycleEvent {
  final UserRole actorRole;

  const TakeWorkOrderEvent(this.actorRole);
}

class ReleaseWorkOrderEvent extends TicketLifecycleEvent {
  final UserRole actorRole;

  const ReleaseWorkOrderEvent(this.actorRole);
}

class ResolveTicketEvent extends TicketLifecycleEvent {
  final UserRole actorRole;
  final PhotoAttachment? proofPhoto;
  final String diagnosisNote;

  const ResolveTicketEvent({
    required this.actorRole,
    required this.proofPhoto,
    required this.diagnosisNote,
  });
}

class TicketLifecycleStateMachine {
  static TicketStatus reduce(
    TicketStatus state,
    TicketLifecycleEvent event,
  ) {
    return switch ((state, event)) {
      (TicketStatus.open, TakeWorkOrderEvent(:final actorRole)) =>
        actorRole == UserRole.admin ? TicketStatus.inProgress : state,
      (TicketStatus.inProgress, ReleaseWorkOrderEvent(:final actorRole)) =>
        actorRole == UserRole.admin ? TicketStatus.open : state,
      (
        TicketStatus.inProgress,
        ResolveTicketEvent(
          :final actorRole,
          :final proofPhoto,
          :final diagnosisNote,
        ),
      ) =>
        actorRole == UserRole.admin &&
                proofPhoto != null &&
                diagnosisNote.trim().isNotEmpty
            ? TicketStatus.resolved
            : state,
      _ => state,
    };
  }
}
