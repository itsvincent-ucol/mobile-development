import 'package:flutter/material.dart';

import '../models/photo_attachment.dart';
import '../models/ticket_enums.dart';

class PhotoAttachmentStrip extends StatelessWidget {
  final List<PhotoAttachment> photos;
  final ValueChanged<PhotoAttachment>? onRemove;

  const PhotoAttachmentStrip({
    super.key,
    required this.photos,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return Card(
        elevation: 0,
        child: const ListTile(
          leading: Icon(Icons.photo_camera_outlined),
          title: Text('Belum ada lampiran foto'),
          subtitle: Text('Tambahkan foto kerusakan atau screenshot kendala.'),
        ),
      );
    }

    return Column(
      children: photos.map((photo) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              photo.source == PhotoSource.camera
                  ? Icons.camera_alt
                  : Icons.photo_library,
            ),
            title: Text(photo.fileName),
            subtitle: Text('Sumber: ${photo.source.displayName}'),
            trailing: onRemove == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onRemove!(photo),
                  ),
          ),
        );
      }).toList(),
    );
  }
}
