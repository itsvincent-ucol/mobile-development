import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/patterns/creational/prototype/ticket_template.dart';
import 'package:fixit/patterns/creational/prototype/ticket_template_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Prototype - TicketTemplate & TicketTemplateRegistry', () {
    test('clone produces an independent copy of checklist', () {
      final original = TicketTemplate(
        id: 'tpl-test',
        templateName: 'Proyektor Gelap',
        defaultTitle: 'Proyektor tidak tampil',
        defaultLocation: 'Ruang 10-A',
        category: DeviceCategory.projector,
        urgency: TicketUrgency.high,
        defaultDescription: 'Layar No Signal.',
        initialChecklist: ['Cek kabel HDMI'],
      );

      final cloned = original.clone();
      cloned.initialChecklist.add('Cek tombol Source');

      expect(original.initialChecklist.length, 1);
      expect(cloned.initialChecklist.length, 2);
      expect(cloned.templateName, original.templateName);
    });

    test('registry seeds default templates and returns cloned instances', () {
      final registry = TicketTemplateRegistry();
      final firstFetch = registry.getById('tpl-projector');
      final secondFetch = registry.getById('tpl-projector');

      expect(firstFetch, isNotNull);
      expect(secondFetch, isNotNull);
      expect(identical(firstFetch, secondFetch), isFalse);

      firstFetch!.initialChecklist.add('Catatan lokal');
      expect(
        secondFetch!.initialChecklist.contains('Catatan lokal'),
        isFalse,
      );
    });
  });
}
