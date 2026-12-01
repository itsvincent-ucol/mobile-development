import 'package:fixit/model/photo_attachment.dart';
import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/patterns/creational/builder/standard_ticket_builder.dart';
import 'package:fixit/patterns/creational/builder/ticket_build_director.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Builder - StandardTicketBuilder & TicketBuildDirector', () {
    test('builds complete ticket with SLA calculation and optional fields', () {
      final createdAt = DateTime(2026, 11, 23, 9, 0);
      final builder = StandardTicketBuilder();

      final ticket = builder
          .setIdentity(id: 'FIX-301', createdAt: createdAt)
          .setIssueDetails(
            title: 'Smartboard tidak merespons sentuhan',
            location: 'Ruang Kelas 12-A',
            category: DeviceCategory.audioSmartboard,
            description: 'Layar sentuh tidak bergerak saat dipakai presentasi.',
            assetCode: 'SMB-12A-01',
          )
          .setReporter(
            name: 'Pak Divi',
            email: 'divi@sekolah.sch.id',
            phone: '081234567801',
          )
          .setUrgency(TicketUrgency.high)
          .attachAiDiagnosis('Kalibrasi sentuh atau kabel USB touch terlepas.')
          .addDamagePhoto(
            PhotoAttachment(
              id: 'p1',
              fileName: 'smartboard_error.jpg',
              source: PhotoSource.camera,
              capturedAt: createdAt,
            ),
          )
          .build();

      expect(ticket.id, 'FIX-301');
      expect(ticket.assetCode, 'SMB-12A-01');
      expect(ticket.damagePhotos.length, 1);
      expect(ticket.dueAt, createdAt.add(const Duration(minutes: 45)));
      expect(ticket.aiDiagnosisSummary, isNotNull);
    });

    test('enforces maximum of 3 damage photos', () {
      final builder = StandardTicketBuilder();
      final now = DateTime(2026, 11, 23, 10, 0);

      for (var i = 1; i <= 3; i++) {
        builder.addDamagePhoto(
          PhotoAttachment(
            id: 'p$i',
            fileName: 'foto_$i.jpg',
            source: PhotoSource.gallery,
            capturedAt: now,
          ),
        );
      }

      expect(
        () => builder.addDamagePhoto(
          PhotoAttachment(
            id: 'p4',
            fileName: 'foto_4.jpg',
            source: PhotoSource.camera,
            capturedAt: now,
          ),
        ),
        throwsStateError,
      );
    });

    test('throws StateError when required fields are missing', () {
      final builder = StandardTicketBuilder();
      expect(() => builder.build(), throwsStateError);
    });

    test('TicketBuildDirector creates urgent and AI-escalated tickets', () {
      final director = TicketBuildDirector(StandardTicketBuilder());

      final urgent = director.buildUrgentClassroomTicket(
        id: 'FIX-302',
        title: 'Proyektor mati total',
        location: 'Ruang 10-B',
        category: DeviceCategory.projector,
        description: 'Tidak ada daya sama sekali.',
        reporterName: 'Pak Divi',
        reporterEmail: 'divi@sekolah.sch.id',
        reporterPhone: '081234567801',
      );

      final escalated = director.buildAiEscalatedTicket(
        id: 'FIX-303',
        title: 'Wi-Fi kelas putus',
        location: 'Ruang 11-A',
        category: DeviceCategory.networkWifi,
        urgency: TicketUrgency.medium,
        description: 'Sudah restart Wi-Fi tetapi tetap tidak konek.',
        aiSummary: 'Perlu cek Access Point.',
        reporterName: 'Pak Divi',
        reporterEmail: 'divi@sekolah.sch.id',
        reporterPhone: '081234567801',
      );

      expect(urgent.urgency, TicketUrgency.high);
      expect(urgent.status, TicketStatus.open);
      expect(escalated.aiDiagnosisSummary, 'Perlu cek Access Point.');
    });
  });
}
