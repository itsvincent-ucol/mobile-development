import 'package:fixit/data/network/base_api_service.dart';
import 'package:fixit/data/network/decorators/auth_api_decorator.dart';
import 'package:fixit/data/network/decorators/caching_api_decorator.dart';
import 'package:fixit/data/network/decorators/logging_api_decorator.dart';
import 'package:fixit/model/it_ticket.dart';
import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/patterns/structural/adapter/ai_diagnosis_adapter.dart';
import 'package:fixit/patterns/structural/adapter/ticket_dto_adapter.dart';
import 'package:fixit/patterns/structural/composite/school_asset_tree_factory.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeApiService implements BaseApiService {
  int getCalls = 0;
  Map<String, dynamic>? lastPostBody;

  @override
  Future<dynamic> getApiResponse(String endpoint) async {
    getCalls += 1;
    return {'endpoint': endpoint, 'calls': getCalls};
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    lastPostBody = data as Map<String, dynamic>;
    return {'posted': true};
  }
}

void main() {
  group('Structural Patterns', () {
    test('Adapter converts Gemini JSON and Ticket DTO into domain models', () {
      final aiAdapter = GeminiResponseAdapter();
      final guide = aiAdapter.adaptDiagnosis({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'structuredJson': {
                    'symptomTitle': 'Proyektor HDMI Putus',
                    'suggestedCategory': 'projector',
                    'suggestedUrgency': 'high',
                    'summary': 'Periksa kabel HDMI.',
                    'steps': ['Cek kabel', 'Tekan Source', 'Atur Duplicate'],
                    'responseTimeMs': 320,
                  },
                },
              ],
            },
          },
        ],
      });

      expect(guide.symptomTitle, 'Proyektor HDMI Putus');
      expect(guide.suggestedCategory, DeviceCategory.projector);
      expect(guide.suggestedUrgency, TicketUrgency.high);
      expect(guide.steps.length, 3);

      final dtoAdapter = TicketDtoAdapter();
      final ticket = dtoAdapter.fromApiDto({
        'ticket_code': 'FIX-901',
        'issue_title': 'Printer Macet',
        'room_location': 'Ruang Guru',
        'device_category': 'printer',
        'priority_level': 'low',
        'ticket_state': 'in_progress',
        'issue_description': 'Kertas tersangkut',
        'reporter_name': 'Pak Divi',
        'reporter_email': 'divi@sekolah.sch.id',
        'reporter_phone': '081234567801',
      });

      expect(ticket.id, 'FIX-901');
      expect(ticket.category, DeviceCategory.printer);
      expect(ticket.status, TicketStatus.inProgress);
    });

    test('Decorator stacks logging, caching, and auth cleanly', () async {
      final fake = _FakeApiService();
      final auth = AuthApiDecorator(fake, tokenProvider: () => 'tok-123');
      final cache = CachingApiDecorator(auth);
      final logger = LoggingApiDecorator(cache);

      await logger.getApiResponse('tickets');
      await logger.getApiResponse('tickets');

      expect(fake.getCalls, 1);
      expect(logger.logs.length, 2);

      await logger.postApiResponse('tickets', {'title': 'Baru'});
      expect(fake.lastPostBody?['auth_token'], 'tok-123');

      await logger.getApiResponse('tickets');
      expect(fake.getCalls, 2);
    });

    test('Composite aggregates devices and active tickets recursively', () {
      final tree = SchoolAssetTreeFactory.createDefaultTree();
      expect(tree.countTotalDevices(), 5);

      final now = DateTime.now();
      final tickets = [
        ItTicket(
          id: 'FIX-1',
          title: 'Proyektor gelap',
          location: 'Ruang Kelas 10-A',
          category: DeviceCategory.projector,
          urgency: TicketUrgency.high,
          status: TicketStatus.open,
          description: 'No signal',
          reporterName: 'Pak Divi',
          reporterEmail: 'divi@sekolah.sch.id',
          reporterPhone: '081234567801',
          assetCode: 'PRJ-10A-02',
          createdAt: now,
          dueAt: now.add(const Duration(minutes: 45)),
        ),
        ItTicket(
          id: 'FIX-2',
          title: 'Printer selesai',
          location: 'Ruang Guru Lt. 1',
          category: DeviceCategory.printer,
          urgency: TicketUrgency.low,
          status: TicketStatus.resolved,
          description: 'Sudah beres',
          reporterName: 'Pak Divi',
          reporterEmail: 'divi@sekolah.sch.id',
          reporterPhone: '081234567801',
          assetCode: 'PRT-RG-04',
          createdAt: now,
          dueAt: now.add(const Duration(hours: 24)),
        ),
      ];

      expect(tree.countActiveTickets(tickets), 1);
    });
  });
}
