import 'ticket_enums.dart';

class PhotoAttachment {
  final String id;
  final String fileName;
  final PhotoSource source;
  final DateTime capturedAt;

  const PhotoAttachment({
    required this.id,
    required this.fileName,
    required this.source,
    required this.capturedAt,
  });
}
