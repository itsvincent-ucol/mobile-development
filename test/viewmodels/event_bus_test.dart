import 'package:fixit/models/fixit_event.dart';
import 'package:fixit/models/fixit_event_bus.dart';
import 'package:fixit/models/user_account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Event-Driven - FixItEventBus', () {
    test('delivers typed events only to matching subscribers', () async {
      final bus = FixItEventBus();
      final themeEvents = <ThemeChangedEvent>[];
      final loginEvents = <UserLoggedInEvent>[];

      final sub1 = bus.on<ThemeChangedEvent>().listen(themeEvents.add);
      final sub2 = bus.on<UserLoggedInEvent>().listen(loginEvents.add);

      bus.publish(ThemeChangedEvent(true));
      bus.publish(
        UserLoggedInEvent(
          const UserAccount(
            id: 'u1',
            name: 'Pak Divi',
            email: 'divi@sekolah.sch.id',
            phone: '081234567801',
            department: 'Ruang 10-A',
            role: UserRole.user,
          ),
        ),
      );

      await Future<void>.delayed(Duration.zero);

      expect(themeEvents.length, 1);
      expect(themeEvents.first.isDark, isTrue);
      expect(loginEvents.length, 1);
      expect(loginEvents.first.account.name, 'Pak Divi');

      await sub1.cancel();
      await sub2.cancel();
      bus.dispose();
    });
  });
}
