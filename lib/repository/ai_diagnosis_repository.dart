import '../data/app_exception.dart';
import '../model/diagnosis_guide.dart';
import '../model/fixit_event.dart';
import '../model/photo_attachment.dart';
import '../patterns/behavioral/strategy/diagnosis_strategy.dart';
import '../patterns/creational/singleton/session_manager.dart';

abstract class AiDiagnosisRepository {
  int get selfSolvedCount;

  Future<DiagnosisGuide> analyzeSymptom(
    String symptom, {
    required DiagnosisStrategy strategy,
  });

  Future<DiagnosisGuide> analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset, {
    required DiagnosisStrategy strategy,
  });

  Future<int> markResolvedBySelf();
}

class FixItAiDiagnosisRepository implements AiDiagnosisRepository {
  final FixItSessionManager _session;

  FixItAiDiagnosisRepository({FixItSessionManager? session})
      : _session = session ?? FixItSessionManager();

  @override
  int get selfSolvedCount => _session.selfSolvedCount;

  @override
  Future<DiagnosisGuide> analyzeSymptom(
    String symptom, {
    required DiagnosisStrategy strategy,
  }) async {
    if (_session.simulateNetworkError && strategy.id == 'gemini_api') {
      throw NoInternetException('Simulasi gagal terhubung ke Gemini API.');
    }
    return strategy.analyzeText(symptom);
  }

  @override
  Future<DiagnosisGuide> analyzePhoto(
    PhotoAttachment photo,
    PhotoDiagnosisPreset preset, {
    required DiagnosisStrategy strategy,
  }) async {
    if (_session.simulateNetworkError && strategy.id == 'gemini_api') {
      throw NoInternetException('Simulasi gagal mengunggah foto ke Gemini API.');
    }
    return strategy.analyzePhoto(photo, preset);
  }

  @override
  Future<int> markResolvedBySelf() async {
    _session.incrementSelfSolvedCount();
    _session.eventBus.publish(SelfServiceSolvedEvent(_session.selfSolvedCount));
    return _session.selfSolvedCount;
  }
}
