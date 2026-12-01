import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';
import 'photo_attachment_strip.dart';

class TechnicianWorkPanel extends StatelessWidget {
  final ItTicket ticket;
  final String technicianName;
  final GlobalKey<FormState> resolveFormKey;
  final TextEditingController diagnosisNoteController;
  final PhotoAttachment? proofPhoto;
  final VoidCallback onTakeWorkOrder;
  final ValueChanged<PhotoSource> onAttachProofPhoto;
  final VoidCallback onRemoveProofPhoto;
  final VoidCallback onResolveTicket;

  const TechnicianWorkPanel({
    super.key,
    required this.ticket,
    required this.technicianName,
    required this.resolveFormKey,
    required this.diagnosisNoteController,
    required this.proofPhoto,
    required this.onTakeWorkOrder,
    required this.onAttachProofPhoto,
    required this.onRemoveProofPhoto,
    required this.onResolveTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Panel Tugas Teknisi ($technicianName)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            if (ticket.status == TicketStatus.open)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onTakeWorkOrder,
                  icon: const Icon(Icons.engineering),
                  label: const Text('Ambil Penugasan (In Progress)'),
                ),
              ),
            if (ticket.status == TicketStatus.inProgress)
              Form(
                key: resolveFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: diagnosisNoteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Diagnosis & Tindakan',
                        hintText:
                            'Contoh: Kabel HDMI diganti dan source proyektor disetel ke HDMI-1.',
                        prefixIcon: Icon(Icons.note_alt_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Catatan perbaikan wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Foto Bukti Perbaikan (Wajib)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                onAttachProofPhoto(PhotoSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Ambil Foto'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                onAttachProofPhoto(PhotoSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Pilih Galeri'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PhotoAttachmentStrip(
                      photos: proofPhoto == null ? const [] : [proofPhoto!],
                      onRemove: (_) => onRemoveProofPhoto(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onResolveTicket,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Selesaikan Tiket (Resolved)'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
