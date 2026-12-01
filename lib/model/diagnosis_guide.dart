import 'photo_attachment.dart';
import 'ticket_enums.dart';

class DiagnosisGuide {
  final String symptomTitle;
  final DeviceCategory suggestedCategory;
  final TicketUrgency suggestedUrgency;
  final String summary;
  final List<String> steps;
  final int responseTimeMs;

  const DiagnosisGuide({
    required this.symptomTitle,
    required this.suggestedCategory,
    required this.suggestedUrgency,
    required this.summary,
    required this.steps,
    required this.responseTimeMs,
  });

  Map<String, dynamic> toJson() {
    return {
      'symptomTitle': symptomTitle,
      'suggestedCategory': suggestedCategory.name,
      'suggestedUrgency': suggestedUrgency.name,
      'summary': summary,
      'steps': steps,
      'responseTimeMs': responseTimeMs,
    };
  }

  factory DiagnosisGuide.fromJson(Map<String, dynamic> json) {
    final categoryName = json['suggestedCategory'] as String? ?? 'computer';
    final urgencyName = json['suggestedUrgency'] as String? ?? 'medium';
    final rawSteps = json['steps'] as List<dynamic>? ?? const [];
    return DiagnosisGuide(
      symptomTitle: json['symptomTitle'] as String? ?? 'Hasil Diagnosis AI',
      suggestedCategory: DeviceCategory.values.firstWhere(
        (item) => item.name == categoryName,
        orElse: () => DeviceCategory.computer,
      ),
      suggestedUrgency: TicketUrgency.values.firstWhere(
        (item) => item.name == urgencyName,
        orElse: () => TicketUrgency.medium,
      ),
      summary: json['summary'] as String? ?? '',
      steps: rawSteps.map((item) => item.toString()).toList(),
      responseTimeMs: json['responseTimeMs'] as int? ?? 400,
    );
  }
}

class PhotoDiagnosisPreset {
  final String id;
  final String label;
  final String fileName;
  final String detectedSymptom;

  const PhotoDiagnosisPreset({
    required this.id,
    required this.label,
    required this.fileName,
    required this.detectedSymptom,
  });
}

class AiDiagnosisEngine {
  static const List<String> commonSymptoms = [
    'Proyektor layar gelap / No Signal',
    'Wi-Fi kelas tidak terhubung',
    'Audio speaker kelas mati',
    'Printer ruang guru paper jam',
    'Komputer lab lambat atau hang',
  ];

  static const List<PhotoDiagnosisPreset> photoPresets = [
    PhotoDiagnosisPreset(
      id: 'cam-prj',
      label: 'Foto Layar Proyektor No Signal',
      fileName: 'cam_proyektor_nosignal.jpg',
      detectedSymptom: 'Proyektor layar gelap / No Signal',
    ),
    PhotoDiagnosisPreset(
      id: 'cam-wifi',
      label: 'Foto Lampu Access Point Wi-Fi Mati',
      fileName: 'cam_ap_wifi_merah.jpg',
      detectedSymptom: 'Wi-Fi kelas tidak terhubung',
    ),
    PhotoDiagnosisPreset(
      id: 'cam-aud',
      label: 'Foto Speaker / Kabel Audio Kelas',
      fileName: 'cam_speaker_audio.jpg',
      detectedSymptom: 'Audio speaker kelas mati',
    ),
    PhotoDiagnosisPreset(
      id: 'cam-prt',
      label: 'Foto Kertas Tersangkut di Printer',
      fileName: 'cam_printer_paperjam.jpg',
      detectedSymptom: 'Printer ruang guru paper jam',
    ),
    PhotoDiagnosisPreset(
      id: 'cam-pc',
      label: 'Foto Layar Error Komputer Lab',
      fileName: 'cam_komputer_error.jpg',
      detectedSymptom: 'Komputer lab lambat atau hang',
    ),
  ];

  static DiagnosisGuide analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset,
  ) {
    final baseGuide = analyzeSymptom(preset.detectedSymptom);
    return DiagnosisGuide(
      symptomTitle: baseGuide.symptomTitle,
      suggestedCategory: baseGuide.suggestedCategory,
      suggestedUrgency: baseGuide.suggestedUrgency,
      summary: 'Deteksi gambar (${photo.fileName}): ${baseGuide.summary}',
      steps: baseGuide.steps,
      responseTimeMs: baseGuide.responseTimeMs,
    );
  }

  static DiagnosisGuide analyzeSymptom(String rawSymptom) {
    final normalized = rawSymptom.toLowerCase();

    if (normalized.contains('proyektor') ||
        normalized.contains('layar') ||
        normalized.contains('hdmi') ||
        normalized.contains('signal')) {
      return const DiagnosisGuide(
        symptomTitle: 'Proyektor Layar Gelap / No Signal',
        suggestedCategory: DeviceCategory.projector,
        suggestedUrgency: TicketUrgency.high,
        summary:
            'Indikasi sumber input (HDMI/VGA) belum sesuai atau kabel longgar di port proyektor.',
        steps: [
          'Pastikan kabel HDMI atau VGA terpasang rapat di laptop dan wall-plate kelas.',
          'Tekan tombol Source / Input pada remote proyektor hingga memilih HDMI-1.',
          'Tekan kombinasi tombol Windows + P di laptop lalu pilih Duplicate.',
        ],
        responseTimeMs: 420,
      );
    }

    if (normalized.contains('wifi') ||
        normalized.contains('wi-fi') ||
        normalized.contains('internet') ||
        normalized.contains('jaringan')) {
      return const DiagnosisGuide(
        symptomTitle: 'Koneksi Wi-Fi Kelas Terputus',
        suggestedCategory: DeviceCategory.networkWifi,
        suggestedUrgency: TicketUrgency.medium,
        summary:
            'Koneksi ke Access Point kelas terhenti atau alamat IP perangkat perlu diperbarui.',
        steps: [
          'Matikan Wi-Fi perangkat selama 10 detik lalu sambungkan ulang ke SSID Sekolah-Guru.',
          'Periksa apakah lampu indikator Access Point di plafon kelas menyala hijau.',
          'Coba buka halaman portal internal sekolah untuk memastikan bukan kendala DNS.',
        ],
        responseTimeMs: 380,
      );
    }

    if (normalized.contains('audio') ||
        normalized.contains('suara') ||
        normalized.contains('speaker') ||
        normalized.contains('smartboard')) {
      return const DiagnosisGuide(
        symptomTitle: 'Audio / Smartboard Tidak Bersuara',
        suggestedCategory: DeviceCategory.audioSmartboard,
        suggestedUrgency: TicketUrgency.medium,
        summary:
            'Output audio laptop kemungkinan masih mengarah ke speaker internal bukan ke perangkat kelas.',
        steps: [
          'Periksa saklar daya amplifier atau speaker aktif di meja guru.',
          'Klik ikon Speaker di pojok kanan bawah laptop lalu pilih output HDMI / External Audio.',
          'Pastikan kabel AUX 3.5mm tidak dalam kondisi mute atau setengah tercabut.',
        ],
        responseTimeMs: 350,
      );
    }

    if (normalized.contains('printer') ||
        normalized.contains('cetak') ||
        normalized.contains('kertas')) {
      return const DiagnosisGuide(
        symptomTitle: 'Printer Gagal Mencetak / Paper Jam',
        suggestedCategory: DeviceCategory.printer,
        suggestedUrgency: TicketUrgency.low,
        summary:
            'Antrean cetak tertahan atau terdapat kertas tersangkut pada roller belakang printer.',
        steps: [
          'Buka penutup belakang printer secara perlahan dan tarik kertas yang tersangkut.',
          'Matikan printer selama 15 detik lalu nyalakan kembali untuk reset sensor.',
          'Pilih printer yang berstatus Ready pada dialog cetak komputer.',
        ],
        responseTimeMs: 410,
      );
    }

    return DiagnosisGuide(
      symptomTitle: rawSymptom.trim().isEmpty
          ? 'Pemeriksaan Kendala Perangkat ICT'
          : rawSymptom.trim(),
      suggestedCategory: DeviceCategory.computer,
      suggestedUrgency: TicketUrgency.medium,
      summary:
          'Lakukan pemeriksaan daya dasar dan koneksi kabel sebelum membuat tiket resmi untuk teknisi.',
      steps: [
        'Pastikan kabel daya perangkat terhubung ke stopkontak dan lampu indikator menyala.',
        'Lakukan restart perangkat satu kali untuk membersihkan proses yang macet.',
        'Catat pesan error atau ambil foto layar jika kendala tetap muncul.',
      ],
      responseTimeMs: 460,
    );
  }
}
