import 'package:flutter/material.dart';

import '../models/diagnosis_guide.dart';
import '../models/it_ticket.dart';
import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../viewmodels/ai_diagnosis_viewmodel.dart';
import '../widgets/camera_capture_sheet.dart';
import '../widgets/diagnosis_result_card.dart';
import '../widgets/photo_attachment_strip.dart';
import 'report_ticket_page.dart';

class AiDiagnosisPage extends StatefulWidget {
  final FixItUiFactory uiFactory;

  const AiDiagnosisPage({
    super.key,
    required this.uiFactory,
  });

  @override
  State<AiDiagnosisPage> createState() => _AiDiagnosisPageState();
}

class _AiDiagnosisPageState extends State<AiDiagnosisPage> {
  final _formKey = GlobalKey<FormState>();
  final _symptomController = TextEditingController();
  final _viewModel = AiDiagnosisViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    _symptomController.dispose();
    super.dispose();
  }

  void _runDiagnosis(String symptomText) {
    _symptomController.text = symptomText;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _viewModel.analyzeText(_symptomController.text);
  }

  Future<void> _openCameraForAiDiagnosis() async {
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
    _viewModel.analyzeCapturedPhoto(selectedPreset);
  }

  Future<void> _markResolvedBySelf() async {
    final guide = _viewModel.currentGuide;
    if (guide == null) {
      return;
    }

    final capturedPhoto = _viewModel.capturedPhoto;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Masalah Teratasi Mandiri'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Keluhan: ${_symptomController.text.trim()}'),
              const SizedBox(height: 6),
              Text('Kategori: ${guide.suggestedCategory.displayName}'),
              if (capturedPhoto != null) ...[
                const SizedBox(height: 6),
                Text('Foto Dianalisis: ${capturedPhoto.fileName}'),
              ],
              const SizedBox(height: 6),
              const Text(
                'Kendala berhasil diselesaikan dengan panduan AI Smart Diagnosis tanpa menunggu teknisi.',
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Selesai'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _viewModel.markResolvedBySelf();
      Navigator.pop(context, true);
    }
  }

  Future<void> _escalateToTicket() async {
    final guide = _viewModel.currentGuide;
    if (guide == null) {
      return;
    }

    final capturedPhoto = _viewModel.capturedPhoto;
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
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final guide = _viewModel.currentGuide;
        final capturedPhoto = _viewModel.capturedPhoto;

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
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _openCameraForAiDiagnosis,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Foto & Analisis AI (Kamera)'),
                  ),
                ),
                if (capturedPhoto != null) ...[
                  const SizedBox(height: 10),
                  PhotoAttachmentStrip(
                    photos: [capturedPhoto],
                    onRemove: (_) => _viewModel.clearCapturedPhoto(),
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
                      onPressed: () => _runDiagnosis(symptom),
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
                              _runDiagnosis(_symptomController.text),
                          icon: const Icon(Icons.auto_fix_high),
                          label: const Text('Analisis Teks Keluhan'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (guide != null) ...[
                  const SizedBox(height: 20),
                  DiagnosisResultCard(
                    guide: guide,
                    checkedSteps: _viewModel.checkedSteps,
                    onToggleStep: _viewModel.toggleStep,
                    onMarkResolved: _markResolvedBySelf,
                    onEscalateToTicket: _escalateToTicket,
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
