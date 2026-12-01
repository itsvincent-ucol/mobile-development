import '../../../model/ticket_enums.dart';
import 'ticket_template.dart';

class TicketTemplateRegistry {
  final Map<String, TicketTemplate> _templates = {};

  TicketTemplateRegistry({bool seedDefaults = true}) {
    if (seedDefaults) {
      _seedDefaultTemplates();
    }
  }

  void _seedDefaultTemplates() {
    register(
      TicketTemplate(
        id: 'tpl-projector',
        templateName: 'Proyektor Kelas No Signal',
        defaultTitle: 'Proyektor tidak menampilkan gambar',
        defaultLocation: 'Ruang Kelas 10-A',
        category: DeviceCategory.projector,
        urgency: TicketUrgency.high,
        defaultDescription:
            'Proyektor menyala tetapi layar menampilkan pesan No Signal saat jam pelajaran.',
        initialChecklist: [
          'Cek kabel HDMI atau VGA di meja guru',
          'Ubah Source input pada remote proyektor',
        ],
      ),
    );
    register(
      TicketTemplate(
        id: 'tpl-wifi',
        templateName: 'Wi-Fi Kelas Terputus',
        defaultTitle: 'Koneksi Wi-Fi kelas tidak bisa diakses',
        defaultLocation: 'Lab Komputer Lt. 3',
        category: DeviceCategory.networkWifi,
        urgency: TicketUrgency.medium,
        defaultDescription:
            'Perangkat guru dan siswa gagal tersambung ke SSID sekolah.',
        initialChecklist: [
          'Periksa lampu indikator Access Point',
          'Coba hubungkan ulang perangkat ke SSID Sekolah-Guru',
        ],
      ),
    );
    register(
      TicketTemplate(
        id: 'tpl-audio',
        templateName: 'Audio / Speaker Kelas Mati',
        defaultTitle: 'Speaker kelas tidak mengeluarkan suara',
        defaultLocation: 'Ruang Kelas 11-B',
        category: DeviceCategory.audioSmartboard,
        urgency: TicketUrgency.medium,
        defaultDescription:
            'Audio presentasi tidak terdengar meskipun volume laptop sudah maksimal.',
        initialChecklist: [
          'Cek daya amplifier speaker kelas',
          'Periksa kabel AUX dan output audio sistem',
        ],
      ),
    );
    register(
      TicketTemplate(
        id: 'tpl-printer',
        templateName: 'Printer Paper Jam',
        defaultTitle: 'Printer ruang guru mengalami paper jam',
        defaultLocation: 'Ruang Guru Lt. 1',
        category: DeviceCategory.printer,
        urgency: TicketUrgency.low,
        defaultDescription:
            'Kertas tersangkut di roller belakang sehingga dokumen ujian tidak tercetak.',
        initialChecklist: [
          'Tarik kertas tersangkut dari penutup belakang',
          'Restart daya printer selama 15 detik',
        ],
      ),
    );
  }

  void register(TicketTemplate template) {
    _templates[template.id] = template.clone();
  }

  bool remove(String id) {
    return _templates.remove(id) != null;
  }

  TicketTemplate? getById(String id) {
    return _templates[id]?.clone();
  }

  List<TicketTemplate> getAll() {
    return _templates.values.map((template) => template.clone()).toList();
  }

  void clear() {
    _templates.clear();
  }
}
