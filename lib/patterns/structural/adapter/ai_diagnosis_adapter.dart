import '../../../model/diagnosis_guide.dart';
import '../../../model/ticket_enums.dart';

abstract class ExternalAiDiagnosisTarget {
  DiagnosisGuide adaptDiagnosis(Map<String, dynamic> rawResponse);
}

class GeminiResponseAdapter implements ExternalAiDiagnosisTarget {
  @override
  DiagnosisGuide adaptDiagnosis(Map<String, dynamic> rawResponse) {
    final candidates = rawResponse['candidates'] as List<dynamic>? ?? const [];
    if (candidates.isNotEmpty) {
      final first = candidates.first as Map<String, dynamic>;
      final content = first['content'] as Map<String, dynamic>? ?? const {};
      final parts = content['parts'] as List<dynamic>? ?? const [];
      if (parts.isNotEmpty) {
        final firstPart = parts.first as Map<String, dynamic>;
        final structured = firstPart['structuredJson'];
        if (structured is Map<String, dynamic>) {
          return DiagnosisGuide.fromJson(structured);
        }
        final text = firstPart['text'] as String? ?? '';
        return _parseTextFallback(text);
      }
    }

    if (rawResponse.containsKey('symptomTitle')) {
      return DiagnosisGuide.fromJson(rawResponse);
    }

    final fallbackText = rawResponse['text'] as String? ??
        rawResponse['summary'] as String? ??
        '';
    return _parseTextFallback(fallbackText);
  }

  DiagnosisGuide _parseTextFallback(String rawText) {
    final lines = rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      return AiDiagnosisEngine.analyzeSymptom('');
    }
    final title = lines.first;
    final steps = lines.length > 1
        ? lines.skip(1).take(3).toList()
        : AiDiagnosisEngine.analyzeSymptom(title).steps;
    return DiagnosisGuide(
      symptomTitle: title,
      suggestedCategory: DeviceCategory.computer,
      suggestedUrgency: TicketUrgency.medium,
      summary: rawText.trim(),
      steps: steps,
      responseTimeMs: 450,
    );
  }
}
