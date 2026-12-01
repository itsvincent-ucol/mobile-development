part of 'pages.dart';

class TicketDetailPage extends StatelessWidget {
  final String ticketId;
  final FixItUiFactory uiFactory;

  const TicketDetailPage({
    super.key,
    required this.ticketId,
    required this.uiFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => TicketDetailViewModel(
        ticketId: ticketId,
        ticketRepository: ctx.read<TicketRepository>(),
        notificationRepository: ctx.read<NotificationRepository>(),
        authRepository: ctx.read<AuthRepository>(),
      ),
      child: _TicketDetailView(uiFactory: uiFactory),
    );
  }
}

class _TicketDetailView extends StatefulWidget {
  final FixItUiFactory uiFactory;

  const _TicketDetailView({required this.uiFactory});

  @override
  State<_TicketDetailView> createState() => _TicketDetailViewState();
}

class _TicketDetailViewState extends State<_TicketDetailView> {
  final _resolveFormKey = GlobalKey<FormState>();
  final _messageFormKey = GlobalKey<FormState>();
  final _diagnosisNoteController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _diagnosisNoteController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _editTicket(ItTicket ticket) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(
          uiFactory: widget.uiFactory,
          editingTicket: ticket,
        ),
      ),
    );
  }

  Future<void> _deleteTicket(
    TicketDetailViewModel viewModel,
    ItTicket ticket,
  ) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Hapus Tiket',
      details: [
        'Hapus tiket ${ticket.id} (${ticket.title})?',
      ],
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      context.read<HomeViewModel>().deleteTicket(ticket);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tiket ${ticket.id} dihapus (dapat di-Undo di Home).'),
        ),
      );
    }
  }

  Future<void> _resolveTicket(
    TicketDetailViewModel viewModel,
    ItTicket ticket,
  ) async {
    if (!_resolveFormKey.currentState!.validate()) {
      return;
    }

    final proof = viewModel.proofPhoto;
    if (proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Foto bukti perbaikan wajib diambil atau diunggah sebelum menyelesaikan tiket.',
          ),
        ),
      );
      return;
    }

    final noteText = _diagnosisNoteController.text.trim();
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Konfirmasi Penyelesaian Tiket',
      details: [
        'Tiket: ${ticket.id}',
        'Teknisi: ${viewModel.activeAccount.name}',
        'Catatan Perbaikan: $noteText',
        'Foto Bukti: ${proof.fileName}',
      ],
      confirmLabel: 'Tandai Resolved',
    );

    if (confirmed && mounted) {
      viewModel.resolveTicket(noteText);
    }
  }

  void _sendMessage(TicketDetailViewModel viewModel) {
    if (!_messageFormKey.currentState!.validate()) {
      return;
    }
    viewModel.sendMessage(_messageController.text);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TicketDetailViewModel>(
      builder: (context, viewModel, child) {
        final ticket = viewModel.ticket;
        if (ticket == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Tiket')),
            body: const Center(child: Text('Tiket tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Detail ${ticket.id}'),
            actions: [
              if (viewModel.canEditTicket)
                IconButton(
                  tooltip: 'Edit Tiket',
                  onPressed: () => _editTicket(ticket),
                  icon: const Icon(Icons.edit_outlined),
                ),
              IconButton(
                tooltip: 'Hapus Tiket',
                onPressed: () => _deleteTicket(viewModel, ticket),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    widget.uiFactory.createStatusBadge(ticket.status),
                    const SizedBox(width: 8),
                    widget.uiFactory.createUrgencyBadge(ticket.urgency),
                    const Spacer(),
                    Text(
                      ticket.urgency.slaDescription,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(ticket.category.icon),
                          title: Text(ticket.category.displayName),
                          subtitle: Text('Lokasi: ${ticket.location}'),
                        ),
                        if (ticket.assetCode != null)
                          Text('Kode Aset: ${ticket.assetCode}'),
                        Text('Deskripsi: ${ticket.description}'),
                        const SizedBox(height: 8),
                        Text(
                          'Pelapor: ${ticket.reporterName} (${ticket.reporterPhone})',
                        ),
                        Text(
                          'Dibuat: ${FixItFormatters.formatDateTime(ticket.createdAt)}',
                        ),
                        Text(
                          'Due Date SLA: ${FixItFormatters.formatDateTime(ticket.dueAt)}',
                        ),
                        if (ticket.assignedTechnician != null)
                          Text('Teknisi: ${ticket.assignedTechnician}'),
                      ],
                    ),
                  ),
                ),
                if (ticket.aiDiagnosisSummary != null) ...[
                  const SizedBox(height: 12),
                  widget.uiFactory.createAlertBanner(
                    title: 'Ringkasan AI Smart Diagnosis',
                    message: ticket.aiDiagnosisSummary!,
                    icon: Icons.smart_toy,
                    isUrgent: false,
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Foto Bukti Kerusakan (${ticket.damagePhotos.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                PhotoAttachmentStrip(photos: ticket.damagePhotos),
                if (ticket.status == TicketStatus.resolved) ...[
                  const SizedBox(height: 14),
                  widget.uiFactory.createAlertBanner(
                    title: 'Dokumentasi Penyelesaian Teknisi',
                    message:
                        '${ticket.diagnosisNote ?? '-'}\nBukti Foto: ${ticket.proofPhoto?.fileName ?? '-'}',
                    icon: Icons.verified,
                    isUrgent: false,
                  ),
                ],
                if (viewModel.canManageTicket &&
                    ticket.status != TicketStatus.resolved) ...[
                  const SizedBox(height: 16),
                  PhotoUploadProgressCard(
                    uploadState: viewModel.uploadState,
                    onCancel: viewModel.cancelProofUpload,
                    onDismiss: viewModel.removeProofPhoto,
                  ),
                  TechnicianWorkPanel(
                    ticket: ticket,
                    technicianName: viewModel.activeAccount.name,
                    resolveFormKey: _resolveFormKey,
                    diagnosisNoteController: _diagnosisNoteController,
                    proofPhoto: viewModel.proofPhoto,
                    onTakeWorkOrder: viewModel.takeWorkOrder,
                    onAttachProofPhoto: viewModel.startSimulatedProofUpload,
                    onRemoveProofPhoto: viewModel.removeProofPhoto,
                    onResolveTicket: () => _resolveTicket(viewModel, ticket),
                  ),
                ],
                const SizedBox(height: 16),
                TicketCommunicationSection(
                  messages: ticket.messages,
                  messageFormKey: _messageFormKey,
                  messageController: _messageController,
                  onSendMessage: () => _sendMessage(viewModel),
                  onDeleteMessage: viewModel.deleteMessage,
                  currentUserName: viewModel.activeAccount.name,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
