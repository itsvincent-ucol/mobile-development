import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';
import 'ticket_command.dart';

class AddDamagePhotoCommand implements TicketCommand {
  final List<PhotoAttachment> targetList;
  final PhotoAttachment photo;

  AddDamagePhotoCommand({
    required this.targetList,
    required this.photo,
  });

  @override
  String get label => 'Tambah foto ${photo.fileName}';

  @override
  void execute() {
    targetList.add(photo);
  }

  @override
  void undo() {
    targetList.removeWhere((item) => item.id == photo.id);
  }
}

class RemoveDamagePhotoCommand implements TicketCommand {
  final List<PhotoAttachment> targetList;
  final PhotoAttachment photo;
  int _removedIndex = -1;

  RemoveDamagePhotoCommand({
    required this.targetList,
    required this.photo,
  });

  @override
  String get label => 'Hapus foto ${photo.fileName}';

  @override
  void execute() {
    _removedIndex = targetList.indexWhere((item) => item.id == photo.id);
    if (_removedIndex != -1) {
      targetList.removeAt(_removedIndex);
    }
  }

  @override
  void undo() {
    if (_removedIndex == -1) {
      targetList.add(photo);
      return;
    }
    final safeIndex = _removedIndex.clamp(0, targetList.length);
    targetList.insert(safeIndex, photo);
  }
}

class ChangeUrgencyCommand implements TicketCommand {
  final TicketUrgency previousUrgency;
  final TicketUrgency nextUrgency;
  final void Function(TicketUrgency urgency) applyUrgency;

  ChangeUrgencyCommand({
    required this.previousUrgency,
    required this.nextUrgency,
    required this.applyUrgency,
  });

  @override
  String get label =>
      'Ubah urgensi ${previousUrgency.displayName} → ${nextUrgency.displayName}';

  @override
  void execute() {
    applyUrgency(nextUrgency);
  }

  @override
  void undo() {
    applyUrgency(previousUrgency);
  }
}

class ToggleDiagnosisStepCommand implements TicketCommand {
  final int stepIndex;
  final bool previousValue;
  final bool nextValue;
  final void Function(int index, bool value) applyStep;

  ToggleDiagnosisStepCommand({
    required this.stepIndex,
    required this.previousValue,
    required this.nextValue,
    required this.applyStep,
  });

  @override
  String get label =>
      'Langkah ${stepIndex + 1}: ${nextValue ? 'Selesai' : 'Batal'}';

  @override
  void execute() {
    applyStep(stepIndex, nextValue);
  }

  @override
  void undo() {
    applyStep(stepIndex, previousValue);
  }
}

class DeleteTicketCommand implements TicketCommand {
  final ItTicket deletedTicket;
  final int previousIndex;
  final void Function(String ticketId) onDelete;
  final void Function(int index, ItTicket ticket) onRestore;

  DeleteTicketCommand({
    required this.deletedTicket,
    required this.previousIndex,
    required this.onDelete,
    required this.onRestore,
  });

  @override
  String get label => 'Hapus tiket ${deletedTicket.id}';

  @override
  void execute() {
    onDelete(deletedTicket.id);
  }

  @override
  void undo() {
    onRestore(previousIndex, deletedTicket);
  }
}
