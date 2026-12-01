import '../models/diagnosis_guide.dart';
import '../models/fixit_event.dart';
import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';
import 'base_viewmodel.dart';

class AiDiagnosisViewModel extends BaseViewModel {
  DiagnosisGuide? _currentGuide;
  PhotoAttachment? _capturedPhoto;
  final List<bool> _checkedSteps = [false, false, false];

  AiDiagnosisViewModel({
    super.session,
    super.eventBus,
  });

  DiagnosisGuide? get currentGuide => _currentGuide;
  PhotoAttachment? get capturedPhoto => _capturedPhoto;
  List<bool> get checkedSteps => List<bool>.unmodifiable(_checkedSteps);

  void analyzeText(String symptomText) {
    _capturedPhoto = null;
    _currentGuide = AiDiagnosisEngine.analyzeSymptom(symptomText);
    _resetCheckedSteps();
    safeNotify();
  }

  PhotoAttachment analyzeCapturedPhoto(PhotoDiagnosisPreset preset) {
    final photo = PhotoAttachment(
      id: 'ai-cam-${DateTime.now().millisecondsSinceEpoch}',
      fileName: preset.fileName,
      source: PhotoSource.camera,
      capturedAt: DateTime.now(),
    );
    _capturedPhoto = photo;
    _currentGuide = AiDiagnosisEngine.analyzePhoto(photo, preset);
    _resetCheckedSteps();
    safeNotify();
    return photo;
  }

  void clearCapturedPhoto() {
    _capturedPhoto = null;
    safeNotify();
  }

  void toggleStep(int index, bool value) {
    if (index >= 0 && index < _checkedSteps.length) {
      _checkedSteps[index] = value;
      safeNotify();
    }
  }

  void markResolvedBySelf() {
    session.incrementSelfSolvedCount();
    publish(SelfServiceSolvedEvent(session.selfSolvedCount));
  }

  void _resetCheckedSteps() {
    for (var i = 0; i < _checkedSteps.length; i++) {
      _checkedSteps[i] = false;
    }
  }
}
