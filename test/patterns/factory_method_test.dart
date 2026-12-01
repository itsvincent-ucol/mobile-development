import 'package:fixit/patterns/creational/factory_method/concrete_notification_creators.dart';
import 'package:fixit/patterns/creational/factory_method/concrete_notifications.dart';
import 'package:fixit/patterns/creational/factory_method/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Factory Method - NotificationCreator', () {
    test('UrgentAlertCreator builds high-priority urgent notification', () {
      final creator = UrgentAlertCreator();
      final notification = creator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-u1',
          ticketId: 'FIX-201',
          title: 'Proyektor Mati',
          body: 'Ruang Kelas 10-A membutuhkan bantuan segera.',
          targetRoleLabel: 'Admin (Teknisi ICT)',
        ),
      );

      expect(notification, isA<UrgentAlertNotification>());
      expect(notification.channelName, 'urgent_alerts');
      expect(notification.soundProfile, 'urgent_siren.wav');
      expect(notification.isHighPriority, isTrue);
      expect(notification.isRead, isFalse);
      expect(notification.summaryLabel(), contains('HIGH URGENCY'));
    });

    test('StatusUpdateCreator builds non-urgent status update notification',
        () {
      final creator = StatusUpdateCreator();
      final notification = creator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-s1',
          ticketId: 'FIX-202',
          title: 'Tiket Diproses',
          body: 'Pak Luwis sedang menuju lokasi.',
          targetRoleLabel: 'User (Guru / Staf)',
        ),
      );

      expect(notification, isA<StatusUpdateNotification>());
      expect(notification.channelName, 'ticket_updates');
      expect(notification.soundProfile, 'chime_soft.wav');
      expect(notification.isHighPriority, isFalse);
    });

    test('DueDateReminderCreator builds SLA reminder notification', () {
      final creator = DueDateReminderCreator();
      final notification = creator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-d1',
          ticketId: 'FIX-203',
          title: 'Pengingat SLA',
          body: 'Sisa waktu 1 jam.',
          targetRoleLabel: 'Admin (Teknisi ICT)',
        ),
      );

      expect(notification, isA<DueDateReminderNotification>());
      expect(notification.channelName, 'sla_reminders');
      expect(notification.soundProfile, 'reminder_bell.wav');
      expect(notification.isHighPriority, isTrue);
    });

    test('dispatchNotification validates empty ticketId', () {
      final creator = UrgentAlertCreator();
      expect(
        () => creator.dispatchNotification(
          const NotificationPayload(
            id: 'ntf-err',
            ticketId: '',
            title: 'Invalid',
            body: 'Body',
            targetRoleLabel: 'Admin (Teknisi ICT)',
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
