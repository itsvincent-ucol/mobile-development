import '../model/photo_attachment.dart';
import '../model/ticket_enums.dart';

sealed class PhotoUploadState {
  const PhotoUploadState();
}

class PhotoUploadIdle extends PhotoUploadState {
  const PhotoUploadIdle();
}

class PhotoUploadSelecting extends PhotoUploadState {
  const PhotoUploadSelecting();
}

class PhotoUploading extends PhotoUploadState {
  final PhotoSource source;
  final int progressPercent;

  const PhotoUploading({
    required this.source,
    required this.progressPercent,
  });
}

class PhotoUploadCompleted extends PhotoUploadState {
  final PhotoAttachment photo;

  const PhotoUploadCompleted(this.photo);
}

class PhotoUploadCancelled extends PhotoUploadState {
  const PhotoUploadCancelled();
}

class PhotoUploadFailed extends PhotoUploadState {
  final PhotoSource source;
  final String message;

  const PhotoUploadFailed({
    required this.source,
    required this.message,
  });
}

sealed class PhotoUploadEvent {
  const PhotoUploadEvent();
}

class PickPhotoRequested extends PhotoUploadEvent {
  final int currentCount;
  final int maxCount;

  const PickPhotoRequested({
    required this.currentCount,
    this.maxCount = 3,
  });
}

class PhotoSelected extends PhotoUploadEvent {
  final PhotoSource source;

  const PhotoSelected(this.source);
}

class PhotoSelectionCancelled extends PhotoUploadEvent {
  const PhotoSelectionCancelled();
}

class UploadProgressUpdated extends PhotoUploadEvent {
  final int percent;

  const UploadProgressUpdated(this.percent);
}

class UploadSucceeded extends PhotoUploadEvent {
  final PhotoAttachment photo;

  const UploadSucceeded(this.photo);
}

class CancelUploadRequested extends PhotoUploadEvent {
  const CancelUploadRequested();
}

class UploadFailedEvent extends PhotoUploadEvent {
  final String message;

  const UploadFailedEvent(this.message);
}

class RetryUploadRequested extends PhotoUploadEvent {
  const RetryUploadRequested();
}

class ResetUploadRequested extends PhotoUploadEvent {
  const ResetUploadRequested();
}

class PhotoUploadStateMachine {
  static PhotoUploadState reduce(
    PhotoUploadState state,
    PhotoUploadEvent event,
  ) {
    return switch ((state, event)) {
      (
        PhotoUploadIdle(),
        PickPhotoRequested(:final currentCount, :final maxCount),
      ) =>
        currentCount < maxCount ? const PhotoUploadSelecting() : state,
      (PhotoUploadSelecting(), PhotoSelected(:final source)) =>
        PhotoUploading(source: source, progressPercent: 10),
      (PhotoUploadSelecting(), PhotoSelectionCancelled()) =>
        const PhotoUploadIdle(),
      (PhotoUploading(:final source), UploadProgressUpdated(:final percent)) =>
        PhotoUploading(
          source: source,
          progressPercent: percent.clamp(0, 100),
        ),
      (PhotoUploading(), UploadSucceeded(:final photo)) =>
        PhotoUploadCompleted(photo),
      (PhotoUploading(), CancelUploadRequested()) =>
        const PhotoUploadCancelled(),
      (PhotoUploading(:final source), UploadFailedEvent(:final message)) =>
        PhotoUploadFailed(source: source, message: message),
      (PhotoUploadFailed(:final source), RetryUploadRequested()) =>
        PhotoUploading(source: source, progressPercent: 10),
      (PhotoUploadCancelled(), ResetUploadRequested()) =>
        const PhotoUploadIdle(),
      (PhotoUploadCompleted(), ResetUploadRequested()) =>
        const PhotoUploadIdle(),
      (PhotoUploadFailed(), ResetUploadRequested()) =>
        const PhotoUploadIdle(),
      _ => state,
    };
  }
}
