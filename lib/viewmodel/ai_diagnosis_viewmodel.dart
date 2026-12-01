import '../data/network/decorators/caching_api_decorator.dart';
import '../data/network/decorators/logging_api_decorator.dart';
import '../data/network/network_api_service.dart';
import '../data/response/api_response.dart';
import '../model/diagnosis_guide.dart';
import '../model/photo_attachment.dart';
import '../model/ticket_enums.dart';
import '../patterns/behavioral/command/concrete_ticket_commands.dart';
import '../patterns/behavioral/command/ticket_command_invoker.dart';
import '../patterns/behavioral/strategy/diagnosis_strategy.dart';
import '../patterns/structural/adapter/ai_diagnosis_adapter.dart';
import '../repository/ai_diagnosis_repository.dart';
import 'base_viewmodel.dart';

class AiDiagnosisViewModel extends BaseViewModel {
  final AiDiagnosisRepository _repository;
  final TicketCommandInvoker _commandInvoker = TicketCommandInvoker();

  DiagnosisStrategy _strategy = const LocalRuleDiagnosisStrategy();
  late final DiagnosisStrategy _geminiStrategy;
  ApiResponse<DiagnosisGuide> _diagnosisResponse = ApiResponse.notStarted();
  DiagnosisGuide? _currentGuide;
  PhotoAttachment? _capturedPhoto;
  final List<bool> _checkedSteps = [false, false, false];

  AiDiagnosisViewModel({
    AiDiagnosisRepository? repository,
    DiagnosisStrategy? initialStrategy,
    super.session,
    super.eventBus,
  }) : _repository = repository ?? FixItAiDiagnosisRepository() {
    _geminiStrategy = GeminiApiDiagnosisStrategy(
      apiService: LoggingApiDecorator(
        CachingApiDecorator(
          NetworkApiService(),
        ),
      ),
      adapter: GeminiResponseAdapter(),
    );
    if (initialStrategy != null) {
      _strategy = initialStrategy;
    }
  }

  DiagnosisStrategy get activeStrategy => _strategy;
  List<DiagnosisStrategy> get availableStrategies => [
        const LocalRuleDiagnosisStrategy(),
        _geminiStrategy,
      ];
  ApiResponse<DiagnosisGuide> get diagnosisResponse => _diagnosisResponse;
  DiagnosisGuide? get currentGuide => _currentGuide;
  PhotoAttachment? get capturedPhoto => _capturedPhoto;
  List<bool> get checkedSteps => List<bool>.unmodifiable(_checkedSteps);
  TicketCommandInvoker get commandInvoker => _commandInvoker;
  bool get canUndo => _commandInvoker.canUndo;
  bool get canRedo => _commandInvoker.canRedo;

  void setDiagnosisStrategy(DiagnosisStrategy strategy) {
    if (_strategy.id != strategy.id) {
      _strategy = strategy;
      safeNotify();
    }
  }

  Future<void> analyzeText(String symptomText) async {
    _capturedPhoto = null;
    _diagnosisResponse = ApiResponse.loading();
    safeNotify();
    try {
      final guide = await _repository.analyzeSymptom(
        symptomText,
        strategy: _strategy,
      );
      _currentGuide = guide;
      _diagnosisResponse = ApiResponse.completed(guide);
      _resetCheckedSteps();
      safeNotify();
    } catch (error) {
      _diagnosisResponse = ApiResponse.error(error.toString());
      safeNotify();
    }
  }

  Future<PhotoAttachment?> analyzeCapturedPhoto(
    PhotoDiagnosisPreset preset,
  ) async {
    final photo = PhotoAttachment(
      id: 'ai-cam-${DateTime.now().millisecondsSinceEpoch}',
      fileName: preset.fileName,
      source: PhotoSource.camera,
      capturedAt: DateTime.now(),
      mimeType: 'image/jpeg',
    );
    _capturedPhoto = photo;
    _diagnosisResponse = ApiResponse.loading();
    safeNotify();
    try {
      final guide = await _repository.analyzePhoto(
        photo,
        preset,
        strategy: _strategy,
      );
      _currentGuide = guide;
      _diagnosisResponse = ApiResponse.completed(guide);
      _resetCheckedSteps();
      safeNotify();
      return photo;
    } catch (error) {
      _diagnosisResponse = ApiResponse.error(error.toString());
      safeNotify();
      return null;
    }
  }

  void clearCapturedPhoto() {
    _capturedPhoto = null;
    safeNotify();
  }

  void toggleStep(int index, bool value) {
    if (index >= 0 && index < _checkedSteps.length) {
      _commandInvoker.executeCommand(
        ToggleDiagnosisStepCommand(
          stepIndex: index,
          previousValue: _checkedSteps[index],
          nextValue: value,
          applyStep: (i, v) {
            _checkedSteps[i] = v;
          },
        ),
      );
      safeNotify();
    }
  }

  void undoStep() {
    if (_commandInvoker.undo()) {
      safeNotify();
    }
  }

  void redoStep() {
    if (_commandInvoker.redo()) {
      safeNotify();
    }
  }

  Future<void> markResolvedBySelf() async {
    await _repository.markResolvedBySelf();
  }

  void _resetCheckedSteps() {
    _commandInvoker.clear();
    for (var i = 0; i < _checkedSteps.length; i++) {
      _checkedSteps[i] = false;
    }
  }
}
