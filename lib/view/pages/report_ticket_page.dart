part of 'pages.dart';

class ReportTicketPage extends StatelessWidget {
  final FixItUiFactory uiFactory;
  final ItTicket? editingTicket;
  final String? initialTitle;
  final String? initialLocation;
  final String? initialAssetCode;
  final DeviceCategory? initialCategory;
  final TicketUrgency? initialUrgency;
  final String? initialDescription;
  final List<PhotoAttachment> initialPhotos;
  final String? aiDiagnosisSummary;

  const ReportTicketPage({
    super.key,
    required this.uiFactory,
    this.editingTicket,
    this.initialTitle,
    this.initialLocation,
    this.initialAssetCode,
    this.initialCategory,
    this.initialUrgency,
    this.initialDescription,
    this.initialPhotos = const [],
    this.aiDiagnosisSummary,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ReportTicketViewModel(
        editingTicket: editingTicket,
        initialCategory: initialCategory ?? DeviceCategory.projector,
        initialUrgency: initialUrgency ?? TicketUrgency.medium,
        initialPhotos: initialPhotos,
        ticketRepository: ctx.read<TicketRepository>(),
        notificationRepository: ctx.read<NotificationRepository>(),
        authRepository: ctx.read<AuthRepository>(),
      ),
      child: _ReportTicketView(
        uiFactory: uiFactory,
        editingTicket: editingTicket,
        initialTitle: initialTitle,
        initialLocation: initialLocation,
        initialAssetCode: initialAssetCode,
        initialDescription: initialDescription,
        aiDiagnosisSummary: aiDiagnosisSummary,
      ),
    );
  }
}

class _ReportTicketView extends StatefulWidget {
  final FixItUiFactory uiFactory;
  final ItTicket? editingTicket;
  final String? initialTitle;
  final String? initialLocation;
  final String? initialAssetCode;
  final String? initialDescription;
  final String? aiDiagnosisSummary;

  const _ReportTicketView({
    required this.uiFactory,
    this.editingTicket,
    this.initialTitle,
    this.initialLocation,
    this.initialAssetCode,
    this.initialDescription,
    this.aiDiagnosisSummary,
  });

  @override
  State<_ReportTicketView> createState() => _ReportTicketViewState();
}

class _ReportTicketViewState extends State<_ReportTicketView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _assetCodeController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _reporterPhoneController;

  @override
  void initState() {
    super.initState();
    final edit = widget.editingTicket;
    final viewModel = context.read<ReportTicketViewModel>();
    _titleController =
        TextEditingController(text: edit?.title ?? widget.initialTitle ?? '');
    _locationController = TextEditingController(
      text: edit?.location ?? widget.initialLocation ?? '',
    );
    _assetCodeController = TextEditingController(
      text: edit?.assetCode ?? widget.initialAssetCode ?? '',
    );
    _descriptionController = TextEditingController(
      text: edit?.description ?? widget.initialDescription ?? '',
    );
    _reporterPhoneController = TextEditingController(
      text: edit?.reporterPhone ?? viewModel.activeAccount.phone,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _assetCodeController.dispose();
    _descriptionController.dispose();
    _reporterPhoneController.dispose();
    super.dispose();
  }

  void _addPhoto(ReportTicketViewModel viewModel, PhotoSource source) {
    if (viewModel.photos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 3 foto pendukung kerusakan.'),
        ),
      );
      return;
    }
    viewModel.startSimulatedPhotoUpload(source);
  }

  Future<void> _submitTicket(ReportTicketViewModel viewModel) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final builtTicket = viewModel.buildDraftTicket(
      title: _titleController.text,
      location: _locationController.text,
      description: _descriptionController.text,
      reporterPhone: _reporterPhoneController.text,
      assetCode: _assetCodeController.text,
      aiDiagnosisSummary: widget.aiDiagnosisSummary,
    );

    final active = viewModel.activeAccount;
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: viewModel.isEditMode
          ? 'Konfirmasi Perbarui Tiket'
          : 'Konfirmasi Kirim Tiket',
      details: [
        'ID Tiket: ${builtTicket.id}',
        'Judul: ${_titleController.text.trim()}',
        'Lokasi: ${_locationController.text.trim()}',
        'Kategori: ${viewModel.selectedCategory.displayName}',
        'Urgensi: ${viewModel.selectedUrgency.displayName} (${viewModel.selectedUrgency.slaDescription})',
        'Pelapor: ${active.name}',
        'No. HP: ${_reporterPhoneController.text.trim()}',
        'Foto Lampiran: ${viewModel.photos.length}/3',
      ],
      confirmLabel: viewModel.isEditMode ? 'Simpan Perubahan' : 'Kirim Tiket',
      cancelLabel: 'Periksa Lagi',
    );

    if (confirmed && mounted) {
      viewModel.commitTicket(builtTicket);
      Navigator.pop(context, builtTicket);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportTicketViewModel>(
      builder: (context, viewModel, child) {
        final active = viewModel.activeAccount;
        final photos = viewModel.photos;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              viewModel.isEditMode
                  ? 'Edit Tiket ${widget.editingTicket!.id}'
                  : 'Buat Tiket Laporan IT',
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommandHistoryBar(
                    canUndo: viewModel.canUndo,
                    canRedo: viewModel.canRedo,
                    historyLog: viewModel.commandInvoker.historyLog,
                    onUndo: viewModel.undo,
                    onRedo: viewModel.redo,
                  ),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _assetCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Kode Aset (Opsional)',
                      hintText: 'Contoh: PRJ-10A-02',
                      prefixIcon: Icon(Icons.qr_code_2),
                      border: OutlineInputBorder(),
                    ),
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
                        selected: viewModel.selectedCategory == category,
                        onSelected: (selected) {
                          if (selected) {
                            viewModel.selectCategory(category);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tingkat Urgensi (${viewModel.selectedUrgency.slaDescription})',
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
                        selected: viewModel.selectedUrgency == urgency,
                        onSelected: (selected) {
                          if (selected) {
                            viewModel.selectUrgency(urgency);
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
                            onPressed: () =>
                                _addPhoto(viewModel, PhotoSource.camera),
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('Kamera'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _addPhoto(viewModel, PhotoSource.gallery),
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: const Text('Galeri'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PhotoUploadProgressCard(
                    uploadState: viewModel.uploadState,
                    onCancel: viewModel.cancelPhotoUpload,
                    onDismiss: viewModel.resetPhotoUpload,
                  ),
                  PhotoAttachmentStrip(
                    photos: photos,
                    onRemove: (photo) => viewModel.removePhoto(photo.id),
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
                      onPressed: () => _submitTicket(viewModel),
                      icon: Icon(viewModel.isEditMode ? Icons.save : Icons.send),
                      label: Text(
                        viewModel.isEditMode
                            ? 'Simpan Perubahan Tiket'
                            : 'Kirim Tiket Laporan',
                      ),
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
