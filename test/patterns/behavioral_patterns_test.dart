import 'package:fixit/model/it_ticket.dart';
import 'package:fixit/model/photo_attachment.dart';
import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/patterns/behavioral/command/concrete_ticket_commands.dart';
import 'package:fixit/patterns/behavioral/command/ticket_command_invoker.dart';
import 'package:fixit/patterns/behavioral/observer/fixit_observer.dart';
import 'package:fixit/patterns/behavioral/observer/ticket_subject.dart';
import 'package:fixit/patterns/behavioral/strategy/ticket_sort_strategy.dart';
import 'package:fixit/patterns/creational/singleton/session_manager.dart';
import 'package:fixit/viewmodel/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestObserver implements FixItObserver {
  int notifications = 0;

  @override
  void onTicketsChanged(List<ItTicket> tickets) {
    notifications += 1;
  }
}

void main() {
  setUp(() {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
  });

  group('Behavioral Patterns', () {
    test('Observer subscribes, notifies, and unsubscribes without leak', () {
      final subject = TicketSubject();
      final observer = _TestObserver();

      subject.addObserver(observer);
      expect(subject.observerCount, 1);

      subject.notifyObservers(const []);
      expect(observer.notifications, 1);

      subject.removeObserver(observer);
      expect(subject.observerCount, 0);

      subject.notifyObservers(const []);
      expect(observer.notifications, 1);

      final vm = HomeViewModel();
      expect(vm.activeSubscriptionCount, greaterThan(0));
      vm.dispose();
      expect(vm.isDisposed, isTrue);
      expect(vm.activeSubscriptionCount, 0);
    });

    test('Strategy swaps ticket sorting algorithms at runtime', () {
      final now = DateTime.now();
      final tLow = ItTicket(
        id: 'T-1',
        title: 'Low',
        location: 'B-Room',
        category: DeviceCategory.printer,
        urgency: TicketUrgency.low,
        status: TicketStatus.open,
        description: 'desc',
        reporterName: 'A',
        reporterEmail: 'a@b.c',
        reporterPhone: '0812345678',
        createdAt: now.subtract(const Duration(hours: 1)),
        dueAt: now.add(const Duration(hours: 23)),
      );
      final tHigh = ItTicket(
        id: 'T-2',
        title: 'High',
        location: 'A-Room',
        category: DeviceCategory.projector,
        urgency: TicketUrgency.high,
        status: TicketStatus.open,
        description: 'desc',
        reporterName: 'B',
        reporterEmail: 'b@b.c',
        reporterPhone: '0812345678',
        createdAt: now.subtract(const Duration(hours: 3)),
        dueAt: now.add(const Duration(minutes: 30)),
      );

      final bySla = const SlaUrgencySortStrategy().sort([tLow, tHigh]);
      expect(bySla.first.id, 'T-2');

      final byNewest = const NewestFirstSortStrategy().sort([tLow, tHigh]);
      expect(byNewest.first.id, 'T-1');

      final byLocation = const LocationOrderSortStrategy().sort([tLow, tHigh]);
      expect(byLocation.first.id, 'T-2');
    });

    test('Command executes, undoes, redoes, and records audit log', () {
      final invoker = TicketCommandInvoker();
      final photos = <PhotoAttachment>[];
      final photo = PhotoAttachment(
        id: 'p1',
        fileName: 'cam_1.jpg',
        source: PhotoSource.camera,
        capturedAt: DateTime.now(),
      );

      invoker.executeCommand(
        AddDamagePhotoCommand(targetList: photos, photo: photo),
      );
      expect(photos.length, 1);
      expect(invoker.canUndo, isTrue);

      invoker.undo();
      expect(photos, isEmpty);
      expect(invoker.canRedo, isTrue);

      invoker.redo();
      expect(photos.length, 1);
      expect(invoker.historyLog.length, 3);
    });
  });
}
