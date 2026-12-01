import 'package:flutter/material.dart';

import '../models/diagnosis_guide.dart';

class CameraCaptureSheet extends StatelessWidget {
  final List<PhotoDiagnosisPreset> presets;
  final ValueChanged<PhotoDiagnosisPreset> onSelectPreset;

  const CameraCaptureSheet({
    super.key,
    required this.presets,
    required this.onSelectPreset,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.camera_alt),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ambil Foto Perangkat Bermasalah',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: presets.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final preset = presets[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      child: Icon(Icons.photo_camera_outlined, size: 20),
                    ),
                    title: Text(preset.label),
                    subtitle: Text(preset.fileName),
                    trailing: const Icon(Icons.auto_fix_high),
                    onTap: () => onSelectPreset(preset),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
