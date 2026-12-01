part of 'pages.dart';

class AiDiagnosisPage extends StatelessWidget {
  final FixItUiFactory uiFactory;

  const AiDiagnosisPage({
    super.key,
    required this.uiFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => AiDiagnosisViewModel(
        repository: ctx.read<AiDiagnosisRepository>(),
      ),
      child: _AiDiagnosisView(uiFactory: uiFactory),
    );
  }
}

class _AiDiagnosisView extends StatefulWidget {
  final FixItUiFactory uiFactory;

  const _AiDiagnosisView({required this.uiFactory});

  @override
  State<_AiDiagnosisView> createState() => _AiDiagnosisViewState();
}

class _AiDiagnosisViewState extends State<_AiDiagnosisView> {
  final _formKey = GlobalKey<FormState>();
  final _symptomController = TextEditingController();

  @override
  void dispose() {
    _symptomController.dispose();
    super.dispose();
  }

  Future<void> _runDiagnosis(
    AiDiagnosisViewModel viewModel,
    String symptomText,
  ) async {
    _symptomController.text = symptomText;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await viewModel.analyzeText(_symptomController.text);
  }

  Future<void> _openCameraForAiDiagnosis(
    AiDiagnosisViewModel viewModel,
  ) async {
    final selectedPreset = await showModalBottomSheet<PhotoDiagnosisPreset>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return CameraCaptureSheet(
          presets: AiDiagnosisEngine.photoPresets,
          onSelectPreset: (preset) => Navigator.pop(sheetContext, preset),
        );
      },
    );

    if (selectedPreset == null || !mounted) {
      return;
    }

    _symptomController.text = selectedPreset.detectedSymptom;
    await viewModel.analyzeCapturedPhoto(selectedPreset);
  }

  Future<void> _markResolvedBySelf(AiDiagnosisViewModel viewModel) async {
    final guide = viewModel.currentGuide;
    if (guide == null) {
      return;
    }

    final capturedPhoto = viewModel.capturedPhoto;
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Masalah Teratasi Mandiri',
      details: [
        'Keluhan: ${_symptomController.text.trim()}',
        'Kategori: ${guide.suggestedCategory.displayName}',
        if (capturedPhoto != null) 'Foto Dianalisis: ${capturedPhoto.fileName}',
        'Kendala berhasil diselesaikan dengan panduan AI Smart Diagnosis tanpa menunggu teknisi.',
      ],
      confirmLabel: 'Selesai',
    );

    if (confirmed && mounted) {
      await viewModel.markResolvedBySelf();
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _escalateToTicket(AiDiagnosisViewModel viewModel) async {
    final guide = viewModel.currentGuide;
    if (guide == null) {
      return;
    }

    final capturedPhoto = viewModel.capturedPhoto;
    final createdTicket = await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(
          uiFactory: widget.uiFactory,
          initialTitle: guide.symptomTitle,
          initialCategory: guide.suggestedCategory,
          initialUrgency: guide.suggestedUrgency,
          initialDescription: _symptomController.text.trim(),
          initialPhotos: capturedPhoto == null ? const [] : [capturedPhoto],
          aiDiagnosisSummary: 'AI Diagnosis: ${guide.summary}',
        ),
      ),
    );

    if (createdTicket != null && mounted) {
      Navigator.pop(context, createdTicket);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AiDiagnosisViewModel>(
      builder: (context, viewModel, child) {
        final guide = viewModel.currentGuide;
        final capturedPhoto = viewModel.capturedPhoto;
        final status = viewModel.diagnosisResponse.status;

        return Scaffold(
          appBar: AppBar(
            title: const Text('AI Smart Diagnosis'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                widget.uiFactory.createAlertBanner(
                  title: 'Pertolongan Pertama Kendala IT',
                  message:
                      'Ketik keluhan, pilih kendala umum, atau foto perangkat langsung untuk panduan langkah demi langkah < 3 detik.',
                  icon: Icons.smart_toy_outlined,
                  isUrgent: false,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: viewModel.availableStrategies.map((strategy) {
                    return ChoiceChip(
                      label: Text(strategy.label),
                      selected: viewModel.activeStrategy.id == strategy.id,
                      onSelected: (_) =>
                          viewModel.setDiagnosisStrategy(strategy),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openCameraForAiDiagnosis(viewModel),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Foto & Analisis AI (Kamera)'),
                  ),
                ),
                if (capturedPhoto != null) ...[
                  const SizedBox(height: 10),
                  PhotoAttachmentStrip(
                    photos: [capturedPhoto],
                    onRemove: (_) => viewModel.clearCapturedPhoto(),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Opsi Kendala Umum',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AiDiagnosisEngine.commonSymptoms.map((symptom) {
                    return ActionChip(
                      avatar: const Icon(Icons.flash_on, size: 16),
                      label: Text(symptom),
                      onPressed: () => _runDiagnosis(viewModel, symptom),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _symptomController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Keluhan Teknis',
                          hintText:
                              'Contoh: Proyektor kelas 10-A layarnya gelap dan No Signal',
                          prefixIcon: Icon(Icons.chat_bubble_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Tuliskan gejala kendala terlebih dahulu';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _runDiagnosis(viewModel, _symptomController.text),
                          icon: const Icon(Icons.auto_fix_high),
                          label: const Text('Analisis Teks Keluhan'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (status == Status.loading) ...[
                  const SizedBox(height: 20),
                  const Center(child: CircularProgressIndicator()),
                ] else if (status == Status.error) ...[
                  const SizedBox(height: 16),
                  widget.uiFactory.createAlertBanner(
                    title: 'Analisis Gagal',
                    message: viewModel.diagnosisResponse.message ??
                        'Terjadi kendala saat menganalisis keluhan.',
                    icon: Icons.error_outline,
                    isUrgent: true,
                  ),
                ] else if (guide != null) ...[
                  const SizedBox(height: 16),
                  CommandHistoryBar(
                    canUndo: viewModel.canUndo,
                    canRedo: viewModel.canRedo,
                    historyLog: viewModel.commandInvoker.historyLog,
                    onUndo: viewModel.undoStep,
                    onRedo: viewModel.redoStep,
                  ),
                  const SizedBox(height: 8),
                  DiagnosisResultCard(
                    guide: guide,
                    checkedSteps: viewModel.checkedSteps,
                    onToggleStep: viewModel.toggleStep,
                    onMarkResolved: () => _markResolvedBySelf(viewModel),
                    onEscalateToTicket: () => _escalateToTicket(viewModel),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
