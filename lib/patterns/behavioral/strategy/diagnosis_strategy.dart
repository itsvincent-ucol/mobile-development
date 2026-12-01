import '../../../data/network/base_api_service.dart';
import '../../../model/diagnosis_guide.dart';
import '../../../model/photo_attachment.dart';
import '../../../shared/shared.dart';
import '../../structural/adapter/ai_diagnosis_adapter.dart';

abstract class DiagnosisStrategy {
  String get id;
  String get label;

  Future<DiagnosisGuide> analyzeText(String symptom);

  Future<DiagnosisGuide> analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset,
  );
}

class LocalRuleDiagnosisStrategy implements DiagnosisStrategy {
  const LocalRuleDiagnosisStrategy();

  @override
  String get id => 'local_rule';

  @override
  String get label => 'Mesin Aturan Lokal (Offline)';

  @override
  Future<DiagnosisGuide> analyzeText(String symptom) async {
    return AiDiagnosisEngine.analyzeSymptom(symptom);
  }

  @override
  Future<DiagnosisGuide> analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset,
  ) async {
    return AiDiagnosisEngine.analyzePhoto(photo, preset);
  }
}

class GeminiApiDiagnosisStrategy implements DiagnosisStrategy {
  final BaseApiService apiService;
  final ExternalAiDiagnosisTarget adapter;

  const GeminiApiDiagnosisStrategy({
    required this.apiService,
    required this.adapter,
  });

  @override
  String get id => 'gemini_api';

  @override
  String get label => 'Google Gemini API (Online)';

  @override
  Future<DiagnosisGuide> analyzeText(String symptom) async {
    if (Const.apiKey.isEmpty) {
      return AiDiagnosisEngine.analyzeSymptom(symptom);
    }
    final response = await apiService.postApiResponse(
      'models/gemini-2.0-flash:generateContent?key=${Const.apiKey}',
      {
        'contents': [
          {
            'parts': [
              {
                'text':
                    'Analisis kendala IT sekolah berikut dan berikan 3 langkah perbaikan singkat: $symptom',
              },
            ],
          },
        ],
      },
    );
    if (response is Map<String, dynamic>) {
      return adapter.adaptDiagnosis(response);
    }
    return AiDiagnosisEngine.analyzeSymptom(symptom);
  }

  @override
  Future<DiagnosisGuide> analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset,
  ) async {
    if (Const.apiKey.isEmpty) {
      return AiDiagnosisEngine.analyzePhoto(photo, preset);
    }
    final response = await apiService.postApiResponse(
      'models/gemini-2.0-flash:generateContent?key=${Const.apiKey}',
      {
        'contents': [
          {
            'parts': [
              {
                'text':
                    'Identifikasi kerusakan perangkat ICT dari foto (${photo.fileName}) dengan gejala: ${preset.detectedSymptom}',
              },
              if (photo.base64Data != null && photo.mimeType != null)
                {
                  'inlineData': {
                    'mimeType': photo.mimeType,
                    'data': photo.base64Data,
                  },
                },
            ],
          },
        ],
      },
    );
    if (response is Map<String, dynamic>) {
      return adapter.adaptDiagnosis(response);
    }
    return AiDiagnosisEngine.analyzePhoto(photo, preset);
  }
}
