import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../models/ticket_enums.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../viewmodels/ticket_detail_viewmodel.dart';
import '../widgets/photo_attachment_strip.dart';
import '../widgets/technician_work_panel.dart';
import '../widgets/ticket_communication_section.dart';

class TicketDetailPage extends StatefulWidget {
  final String ticketId;
  final FixItUiFactory uiFactory;

  const TicketDetailPage({
    super.key,
    required this.ticketId,
    required this.uiFactory,
  });

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  final _resolveFormKey = GlobalKey<FormState>();
  final _messageFormKey = GlobalKey<FormState>();
  final _diagnosisNoteController = TextEditingController();
  final _messageController = TextEditingController();
  late final TicketDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TicketDetailViewModel(ticketId: widget.ticketId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _diagnosisNoteController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _resolveTicket(ItTicket ticket) async {
    if (!_resolveFormKey.currentState!.validate()) {
      return;
    }

    final proof = _viewModel.proofPhoto;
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
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Penyelesaian Tiket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tiket: ${ticket.id}'),
              Text('Teknisi: ${_viewModel.activeAccount.name}'),
              Text('Catatan Perbaikan: $noteText'),
              Text('Foto Bukti: ${proof.fileName}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Tandai Resolved'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _viewModel.resolveTicket(noteText);
    }
  }

  void _sendMessage() {
    if (!_messageFormKey.currentState!.validate()) {
      return;
    }
    _viewModel.sendMessage(_messageController.text);
    _messageController.clear();
  }

  String _formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final ticket = _viewModel.ticket;
        if (ticket == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Tiket')),
            body: const Center(child: Text('Tiket tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Detail ${ticket.id}'),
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
                        Text('Deskripsi: ${ticket.description}'),
                        const SizedBox(height: 8),
                        Text(
                          'Pelapor: ${ticket.reporterName} (${ticket.reporterPhone})',
                        ),
                        Text('Dibuat: ${_formatDateTime(ticket.createdAt)}'),
                        Text('Due Date SLA: ${_formatDateTime(ticket.dueAt)}'),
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
                if (_viewModel.canManageTicket &&
                    ticket.status != TicketStatus.resolved) ...[
                  const SizedBox(height: 16),
                  TechnicianWorkPanel(
                    ticket: ticket,
                    technicianName: _viewModel.activeAccount.name,
                    resolveFormKey: _resolveFormKey,
                    diagnosisNoteController: _diagnosisNoteController,
                    proofPhoto: _viewModel.proofPhoto,
                    onTakeWorkOrder: _viewModel.takeWorkOrder,
                    onAttachProofPhoto: _viewModel.attachProofPhoto,
                    onRemoveProofPhoto: _viewModel.removeProofPhoto,
                    onResolveTicket: () => _resolveTicket(ticket),
                  ),
                ],
                const SizedBox(height: 16),
                TicketCommunicationSection(
                  messages: ticket.messages,
                  messageFormKey: _messageFormKey,
                  messageController: _messageController,
                  onSendMessage: _sendMessage,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
