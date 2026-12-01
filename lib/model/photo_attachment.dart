import 'ticket_enums.dart';

class PhotoAttachment {
  final String id;
  final String fileName;
  final PhotoSource source;
  final DateTime capturedAt;
  final String? remoteUrl;
  final String? mimeType;
  final String? base64Data;

  const PhotoAttachment({
    required this.id,
    required this.fileName,
    required this.source,
    required this.capturedAt,
    this.remoteUrl,
    this.mimeType,
    this.base64Data,
  });

  PhotoAttachment copyWith({
    String? id,
    String? fileName,
    PhotoSource? source,
    DateTime? capturedAt,
    String? remoteUrl,
    String? mimeType,
    String? base64Data,
  }) {
    return PhotoAttachment(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      source: source ?? this.source,
      capturedAt: capturedAt ?? this.capturedAt,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      mimeType: mimeType ?? this.mimeType,
      base64Data: base64Data ?? this.base64Data,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'source': source.name,
      'capturedAt': capturedAt.toIso8601String(),
      'remoteUrl': remoteUrl,
      'mimeType': mimeType,
      'base64Data': base64Data,
    };
  }

  factory PhotoAttachment.fromJson(Map<String, dynamic> json) {
    final sourceName = json['source'] as String? ?? 'camera';
    final parsedSource = PhotoSource.values.firstWhere(
      (item) => item.name == sourceName,
      orElse: () => PhotoSource.camera,
    );
    return PhotoAttachment(
      id: json['id'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      source: parsedSource,
      capturedAt: DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
          DateTime.now(),
      remoteUrl: json['remoteUrl'] as String?,
      mimeType: json['mimeType'] as String?,
      base64Data: json['base64Data'] as String?,
    );
  }
}
