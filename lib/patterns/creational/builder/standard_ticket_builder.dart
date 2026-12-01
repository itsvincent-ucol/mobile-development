import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';
import '../../../model/ticket_message.dart';
import 'ticket_builder.dart';

class StandardTicketBuilder implements TicketBuilder {
  static const int maxDamagePhotos = 3;

  String? _id;
  String? _title;
  String? _location;
  DeviceCategory? _category;
  TicketUrgency _urgency = TicketUrgency.medium;
  TicketStatus _status = TicketStatus.open;
  String? _description;
  String? _reporterName;
  String? _reporterEmail;
  String? _reporterPhone;
  String? _assetCode;
  String? _aiDiagnosisSummary;
  String? _assignedTechnician;
  String? _diagnosisNote;
  PhotoAttachment? _proofPhoto;
  DateTime? _createdAt;
  final List<PhotoAttachment> _damagePhotos = [];
  final List<TicketMessage> _messages = [];

  @override
  TicketBuilder reset() {
    _id = null;
    _title = null;
    _location = null;
    _category = null;
    _urgency = TicketUrgency.medium;
    _status = TicketStatus.open;
    _description = null;
    _reporterName = null;
    _reporterEmail = null;
    _reporterPhone = null;
    _assetCode = null;
    _aiDiagnosisSummary = null;
    _assignedTechnician = null;
    _diagnosisNote = null;
    _proofPhoto = null;
    _createdAt = null;
    _damagePhotos.clear();
    _messages.clear();
    return this;
  }

  @override
  TicketBuilder setIdentity({
    required String id,
    DateTime? createdAt,
  }) {
    _id = id;
    _createdAt = createdAt;
    return this;
  }

  @override
  TicketBuilder setIssueDetails({
    required String title,
    required String location,
    required DeviceCategory category,
    required String description,
    String? assetCode,
  }) {
    _title = title.trim();
    _location = location.trim();
    _category = category;
    _description = description.trim();
    final trimmedAsset = assetCode?.trim();
    _assetCode = (trimmedAsset == null || trimmedAsset.isEmpty)
        ? null
        : trimmedAsset;
    return this;
  }

  @override
  TicketBuilder setReporter({
    required String name,
    required String email,
    required String phone,
  }) {
    _reporterName = name.trim();
    _reporterEmail = email.trim();
    _reporterPhone = phone.trim();
    return this;
  }

  @override
  TicketBuilder setUrgency(TicketUrgency urgency) {
    _urgency = urgency;
    return this;
  }

  @override
  TicketBuilder setStatus(TicketStatus status) {
    _status = status;
    return this;
  }

  @override
  TicketBuilder addDamagePhoto(PhotoAttachment photo) {
    if (_damagePhotos.length >= maxDamagePhotos) {
      throw StateError('Maksimal 3 foto pendukung diperbolehkan');
    }
    _damagePhotos.add(photo);
    return this;
  }

  @override
  TicketBuilder attachAiDiagnosis(String summary) {
    final trimmed = summary.trim();
    if (trimmed.isNotEmpty) {
      _aiDiagnosisSummary = trimmed;
    }
    return this;
  }

  @override
  TicketBuilder assignTechnician(String technicianName) {
    final trimmed = technicianName.trim();
    if (trimmed.isNotEmpty) {
      _assignedTechnician = trimmed;
    }
    return this;
  }

  @override
  TicketBuilder setResolution({
    required String diagnosisNote,
    required PhotoAttachment proofPhoto,
  }) {
    _diagnosisNote = diagnosisNote.trim();
    _proofPhoto = proofPhoto;
    return this;
  }

  @override
  TicketBuilder addMessage(TicketMessage message) {
    _messages.add(message);
    return this;
  }

  @override
  ItTicket build() {
    if (_title == null || _title!.isEmpty) {
      throw StateError('Judul tiket wajib diisi');
    }
    if (_location == null || _location!.isEmpty) {
      throw StateError('Lokasi ruangan wajib diisi');
    }
    if (_category == null) {
      throw StateError('Kategori perangkat wajib dipilih');
    }
    if (_description == null || _description!.isEmpty) {
      throw StateError('Deskripsi kendala wajib diisi');
    }
    if (_reporterName == null ||
        _reporterName!.isEmpty ||
        _reporterEmail == null ||
        _reporterEmail!.isEmpty ||
        _reporterPhone == null ||
        _reporterPhone!.isEmpty) {
      throw StateError('Data pelapor wajib lengkap');
    }

    final created = _createdAt ?? DateTime.now();
    final ticketId = _id ?? 'FIX-${created.millisecondsSinceEpoch % 100000}';
    final due = created.add(_urgency.slaWindow);

    return ItTicket(
      id: ticketId,
      title: _title!,
      location: _location!,
      category: _category!,
      urgency: _urgency,
      status: _status,
      description: _description!,
      reporterName: _reporterName!,
      reporterEmail: _reporterEmail!,
      reporterPhone: _reporterPhone!,
      assetCode: _assetCode,
      aiDiagnosisSummary: _aiDiagnosisSummary,
      assignedTechnician: _assignedTechnician,
      diagnosisNote: _diagnosisNote,
      damagePhotos: List<PhotoAttachment>.unmodifiable(_damagePhotos),
      proofPhoto: _proofPhoto,
      messages: List<TicketMessage>.unmodifiable(_messages),
      createdAt: created,
      dueAt: due,
    );
  }
}
