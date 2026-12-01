import 'package:flutter/material.dart';

import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../viewmodels/report_ticket_viewmodel.dart';
import '../widgets/photo_attachment_strip.dart';

class ReportTicketPage extends StatefulWidget {
  final FixItUiFactory uiFactory;
  final String? initialTitle;
  final String? initialLocation;
  final DeviceCategory? initialCategory;
  final TicketUrgency? initialUrgency;
  final String? initialDescription;
  final List<PhotoAttachment> initialPhotos;
  final String? aiDiagnosisSummary;

  const ReportTicketPage({
    super.key,
    required this.uiFactory,
    this.initialTitle,
    this.initialLocation,
    this.initialCategory,
    this.initialUrgency,
    this.initialDescription,
    this.initialPhotos = const [],
    this.aiDiagnosisSummary,
  });

  @override
  State<ReportTicketPage> createState() => _ReportTicketPageState();
}

class _ReportTicketPageState extends State<ReportTicketPage> {
  final _formKey = GlobalKey<FormState>();
  late final ReportTicketViewModel _viewModel;
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _reporterPhoneController;

  @override
  void initState() {
    super.initState();
    _viewModel = ReportTicketViewModel(
      initialCategory: widget.initialCategory ?? DeviceCategory.projector,
      initialUrgency: widget.initialUrgency ?? TicketUrgency.medium,
      initialPhotos: widget.initialPhotos,
    );
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _locationController =
        TextEditingController(text: widget.initialLocation ?? '');
    _descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    _reporterPhoneController =
        TextEditingController(text: _viewModel.activeAccount.phone);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _reporterPhoneController.dispose();
    super.dispose();
  }

  void _addPhoto(PhotoSource source) {
    final added = _viewModel.addPhoto(source);
    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 3 foto pendukung kerusakan.'),
        ),
      );
    }
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final builtTicket = _viewModel.buildDraftTicket(
      title: _titleController.text,
      location: _locationController.text,
      description: _descriptionController.text,
      reporterPhone: _reporterPhoneController.text,
      aiDiagnosisSummary: widget.aiDiagnosisSummary,
    );

    final active = _viewModel.activeAccount;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Kirim Tiket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID Tiket: ${builtTicket.id}'),
              Text('Judul: ${_titleController.text.trim()}'),
              Text('Lokasi: ${_locationController.text.trim()}'),
              Text('Kategori: ${_viewModel.selectedCategory.displayName}'),
              Text(
                'Urgensi: ${_viewModel.selectedUrgency.displayName} (${_viewModel.selectedUrgency.slaDescription})',
              ),
              Text('Pelapor: ${active.name}'),
              Text('No. HP: ${_reporterPhoneController.text.trim()}'),
              Text('Foto Lampiran: ${_viewModel.photos.length}/3'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Periksa Lagi'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Kirim Tiket'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _viewModel.commitTicket(builtTicket);
      Navigator.pop(context, builtTicket);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final active = _viewModel.activeAccount;
        final photos = _viewModel.photos;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Buat Tiket Laporan IT'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.aiDiagnosisSummary != null &&
                      widget.aiDiagnosisSummary!.isNotEmpty) ...[
                    widget.uiFactory.createAlertBanner(
                      title: 'Konteks AI Smart Diagnosis Terlampir',
                      message: widget.aiDiagnosisSummary!,
                      icon: Icons.smart_toy,
                      isUrgent: false,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Judul Masalah',
                      hintText: 'Contoh: Proyektor kelas tidak tampil gambar',
                      prefixIcon: Icon(Icons.title),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Judul masalah wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi (Ruangan / Lab)',
                      hintText: 'Contoh: Ruang Kelas 10-A',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Lokasi ruangan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Kategori Perangkat',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DeviceCategory.values.map((category) {
                      return ChoiceChip(
                        avatar: Icon(category.icon, size: 16),
                        label: Text(category.displayName),
                        selected: _viewModel.selectedCategory == category,
                        onSelected: (selected) {
                          if (selected) {
                            _viewModel.selectCategory(category);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tingkat Urgensi (${_viewModel.selectedUrgency.slaDescription})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: TicketUrgency.values.map((urgency) {
                      return ChoiceChip(
                        label: Text(urgency.displayName),
                        selected: _viewModel.selectedUrgency == urgency,
                        onSelected: (selected) {
                          if (selected) {
                            _viewModel.selectUrgency(urgency);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Singkat Kerusakan',
                      hintText: 'Jelaskan gejala perangkat secara spesifik',
                      prefixIcon: Icon(Icons.description_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Deskripsi kerusakan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Foto Kerusakan (${photos.length}/3)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _addPhoto(PhotoSource.camera),
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('Kamera'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => _addPhoto(PhotoSource.gallery),
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: const Text('Galeri'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PhotoAttachmentStrip(
                    photos: photos,
                    onRemove: (photo) => _viewModel.removePhoto(photo.id),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text('Pelapor: ${active.name}'),
                      subtitle: Text(active.email),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _reporterPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP Kontak di Lokasi',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^[0-9]{8,15}$').hasMatch(value.trim())) {
                        return 'Nomor HP harus 8-15 digit angka';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitTicket,
                      icon: const Icon(Icons.send),
                      label: const Text('Kirim Tiket Laporan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
