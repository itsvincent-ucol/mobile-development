part of 'widgets.dart';

class PhotoUploadProgressCard extends StatelessWidget {
  final PhotoUploadState uploadState;
  final VoidCallback onCancel;
  final VoidCallback onDismiss;

  const PhotoUploadProgressCard({
    super.key,
    required this.uploadState,
    required this.onCancel,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (uploadState is PhotoUploadIdle) {
      return const SizedBox.shrink();
    }

    if (uploadState is PhotoUploading) {
      final uploading = uploadState as PhotoUploading;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mengunggah foto (${uploading.source.displayName}) ${uploading.progressPercent}%',
                    ),
                  ),
                  TextButton(
                    onPressed: onCancel,
                    child: const Text('Batal'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: uploading.progressPercent / 100),
            ],
          ),
        ),
      );
    }

    if (uploadState is PhotoUploadCancelled) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.cancel_outlined),
          title: const Text('Unggahan foto dibatalkan'),
          trailing: IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close),
          ),
        ),
      );
    }

    if (uploadState is PhotoUploadFailed) {
      final failed = uploadState as PhotoUploadFailed;
      return Card(
        child: ListTile(
          leading: Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(failed.message),
          trailing: IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
