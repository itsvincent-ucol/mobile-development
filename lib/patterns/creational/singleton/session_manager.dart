import '../../../model/fixit_event_bus.dart';
import '../../../model/it_ticket.dart';
import '../../../model/photo_attachment.dart';
import '../../../model/ticket_enums.dart';
import '../../../model/ticket_message.dart';
import '../../../model/user_account.dart';
import '../builder/standard_ticket_builder.dart';
import '../factory_method/concrete_notification_creators.dart';
import '../factory_method/fixit_notification.dart';
import '../factory_method/notification_payload.dart';
import '../prototype/ticket_template.dart';
import '../prototype/ticket_template_registry.dart';

class FixItSessionManager {
  static final FixItSessionManager _instance = FixItSessionManager._internal();

  factory FixItSessionManager() {
    return _instance;
  }

  FixItSessionManager._internal() {
    resetToDefaults();
  }

  UserAccount? _currentUser;
  final List<ItTicket> _tickets = [];
  final List<FixItNotification> _notifications = [];
  final TicketTemplateRegistry _templateRegistry = TicketTemplateRegistry();
  final FixItEventBus _eventBus = FixItEventBus();
  int _selfSolvedCount = 4;
  int _ticketSequence = 104;
  bool _simulateNetworkError = false;

  bool get isLoggedIn => _currentUser != null;
  UserAccount? get currentUser => _currentUser;
  UserAccount get activeAccount => _currentUser ?? demoAccounts.first;
  List<ItTicket> get tickets => List<ItTicket>.unmodifiable(_tickets);
  List<FixItNotification> get notifications =>
      List<FixItNotification>.unmodifiable(_notifications);
  TicketTemplateRegistry get templateRegistry => _templateRegistry;
  FixItEventBus get eventBus => _eventBus;
  int get selfSolvedCount => _selfSolvedCount;
  bool get simulateNetworkError => _simulateNetworkError;

  void setSimulateNetworkError(bool value) {
    _simulateNetworkError = value;
  }

  int get unreadNotificationCount {
    final roleLabel = activeAccount.role.displayName;
    return _notifications
        .where((item) => !item.isRead && item.targetRoleLabel == roleLabel)
        .length;
  }

  List<UserAccount> get demoAccounts => const [
        UserAccount(
          id: 'usr-divi',
          name: 'Pak Divi',
          email: 'divi.guru@sekolah.sch.id',
          phone: '081234567801',
          department: 'Guru Senior IPA - Ruang 10-A',
          role: UserRole.user,
        ),
        UserAccount(
          id: 'usr-luwis',
          name: 'Pak Luwis',
          email: 'luwis.ict@sekolah.sch.id',
          phone: '081234567802',
          department: 'Teknisi ICT - Lab Komputer Lt. 3',
          role: UserRole.admin,
        ),
      ];

  String nextTicketId() {
    _ticketSequence += 1;
    return 'FIX-$_ticketSequence';
  }

  UserAccount login({
    required String email,
    required UserRole role,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    for (final account in demoAccounts) {
      if (account.email.toLowerCase() == normalizedEmail &&
          account.role == role) {
        _currentUser = account;
        return account;
      }
    }

    final localPart = normalizedEmail.split('@').first;
    final cleanName = localPart.isEmpty
        ? (role == UserRole.admin ? 'Teknisi ICT' : 'Guru / Staf')
        : localPart
            .split(RegExp(r'[._-]'))
            .where((part) => part.isNotEmpty)
            .map((part) =>
                part[0].toUpperCase() + part.substring(1).toLowerCase())
            .join(' ');

    final created = UserAccount(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      email: email.trim(),
      phone: role == UserRole.admin ? '081234567802' : '081234567801',
      department: role == UserRole.admin
          ? 'Tim Teknisi ICT Sekolah'
          : 'Guru / Staf Sekolah',
      role: role,
    );
    _currentUser = created;
    return created;
  }

  void logout() {
    _currentUser = null;
  }

  UserAccount updateProfile({
    required String name,
    required String phone,
    required String department,
  }) {
    final current = activeAccount;
    final updated = current.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      department: department.trim(),
    );
    _currentUser = updated;
    return updated;
  }

  void incrementSelfSolvedCount() {
    _selfSolvedCount += 1;
  }

  void addTicket(ItTicket ticket) {
    _tickets.insert(0, ticket);
  }

  void insertTicketAt(int index, ItTicket ticket) {
    final safeIndex = index.clamp(0, _tickets.length);
    _tickets.insert(safeIndex, ticket);
  }

  int indexOfTicket(String ticketId) {
    return _tickets.indexWhere((item) => item.id == ticketId);
  }

  bool deleteTicket(String ticketId) {
    final before = _tickets.length;
    _tickets.removeWhere((item) => item.id == ticketId);
    return _tickets.length < before;
  }

  ItTicket? findTicketById(String ticketId) {
    for (final ticket in _tickets) {
      if (ticket.id == ticketId) {
        return ticket;
      }
    }
    return null;
  }

  void updateTicket(ItTicket updated) {
    final index = _tickets.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      _tickets[index] = updated;
    }
  }

  void addTicketMessage(String ticketId, TicketMessage message) {
    final existing = findTicketById(ticketId);
    if (existing == null) {
      return;
    }
    final updatedMessages = [...existing.messages, message];
    updateTicket(existing.copyWith(messages: updatedMessages));
  }

  bool deleteTicketMessage(String ticketId, String messageId) {
    final existing = findTicketById(ticketId);
    if (existing == null) {
      return false;
    }
    final updatedMessages =
        existing.messages.where((msg) => msg.id != messageId).toList();
    if (updatedMessages.length == existing.messages.length) {
      return false;
    }
    updateTicket(existing.copyWith(messages: updatedMessages));
    return true;
  }

  void addNotification(FixItNotification notification) {
    _notifications.insert(0, notification);
  }

  void markNotificationRead(String notificationId) {
    for (final item in _notifications) {
      if (item.id == notificationId) {
        item.isRead = true;
        break;
      }
    }
  }

  void markAllNotificationsRead(String targetRoleLabel) {
    for (final item in _notifications) {
      if (item.targetRoleLabel == targetRoleLabel) {
        item.isRead = true;
      }
    }
  }

  bool deleteNotification(String notificationId) {
    final before = _notifications.length;
    _notifications.removeWhere((item) => item.id == notificationId);
    return _notifications.length < before;
  }

  void clearReadNotifications(String targetRoleLabel) {
    _notifications.removeWhere(
      (item) => item.isRead && item.targetRoleLabel == targetRoleLabel,
    );
  }

  void registerTemplate(TicketTemplate template) {
    _templateRegistry.register(template);
  }

  bool deleteTemplate(String templateId) {
    return _templateRegistry.remove(templateId);
  }

  void resetToDefaults({bool startLoggedIn = false}) {
    _currentUser = startLoggedIn ? demoAccounts.first : null;
    _selfSolvedCount = 4;
    _ticketSequence = 104;
    _simulateNetworkError = false;
    _tickets.clear();
    _notifications.clear();
    _templateRegistry.clear();
    final seededRegistry = TicketTemplateRegistry();
    for (final template in seededRegistry.getAll()) {
      _templateRegistry.register(template);
    }

    final now = DateTime.now();
    final builder = StandardTicketBuilder();

    final urgentProjector = builder
        .reset()
        .setIdentity(
          id: 'FIX-101',
          createdAt: now.subtract(const Duration(minutes: 18)),
        )
        .setIssueDetails(
          title: 'Proyektor kelas layar gelap saat jam mengajar',
          location: 'Ruang Kelas 10-A',
          category: DeviceCategory.projector,
          description:
              'Lampu proyektor menyala tetapi tampilan tetap No Signal di layar kelas.',
          assetCode: 'PRJ-10A-02',
        )
        .setReporter(
          name: 'Pak Divi',
          email: 'divi.guru@sekolah.sch.id',
          phone: '081234567801',
        )
        .setUrgency(TicketUrgency.high)
        .setStatus(TicketStatus.open)
        .attachAiDiagnosis(
          'AI Diagnosis: Kabel HDMI dan Source proyektor sudah dicek, tetap No Signal.',
        )
        .addDamagePhoto(
          PhotoAttachment(
            id: 'ph-101',
            fileName: 'proyektor_10a_nosignal.jpg',
            source: PhotoSource.camera,
            capturedAt: now.subtract(const Duration(minutes: 17)),
          ),
        )
        .addMessage(
          TicketMessage(
            id: 'msg-1',
            senderName: 'Pak Divi',
            senderRoleLabel: 'User',
            content: 'Mohon bantu segera, kelas sudah menunggu materi.',
            sentAt: now.subtract(const Duration(minutes: 15)),
          ),
        )
        .build();

    final wifiLab = builder
        .reset()
        .setIdentity(
          id: 'FIX-102',
          createdAt: now.subtract(const Duration(hours: 2)),
        )
        .setIssueDetails(
          title: 'Access Point Wi-Fi Lab Komputer putus berkala',
          location: 'Lab Komputer Lt. 3',
          category: DeviceCategory.networkWifi,
          description:
              'Koneksi internet siswa di baris belakang sering disconnect setiap 5 menit.',
          assetCode: 'AP-LAB3-01',
        )
        .setReporter(
          name: 'Bu Rina',
          email: 'rina.tik@sekolah.sch.id',
          phone: '081234567890',
        )
        .setUrgency(TicketUrgency.medium)
        .setStatus(TicketStatus.inProgress)
        .assignTechnician('Pak Luwis')
        .addDamagePhoto(
          PhotoAttachment(
            id: 'ph-102',
            fileName: 'ap_indicator_amber.jpg',
            source: PhotoSource.gallery,
            capturedAt: now.subtract(const Duration(hours: 2)),
          ),
        )
        .build();

    final printerResolved = builder
        .reset()
        .setIdentity(
          id: 'FIX-103',
          createdAt: now.subtract(const Duration(hours: 5)),
        )
        .setIssueDetails(
          title: 'Printer Ruang Guru paper jam pada tray utama',
          location: 'Ruang Guru Lt. 1',
          category: DeviceCategory.printer,
          description:
              'Printer berhenti mencetak soal latihan karena kertas tersangkut.',
          assetCode: 'PRT-RG-04',
        )
        .setReporter(
          name: 'Pak Divi',
          email: 'divi.guru@sekolah.sch.id',
          phone: '081234567801',
        )
        .setUrgency(TicketUrgency.low)
        .setStatus(TicketStatus.resolved)
        .assignTechnician('Pak Luwis')
        .setResolution(
          diagnosisNote:
              'Kertas tersangkut dibersihkan dari roller belakang dan test print berhasil.',
          proofPhoto: PhotoAttachment(
            id: 'ph-103-proof',
            fileName: 'bukti_printer_normal.jpg',
            source: PhotoSource.camera,
            capturedAt: now.subtract(const Duration(hours: 4)),
          ),
        )
        .build();

    _tickets.addAll([urgentProjector, wifiLab, printerResolved]);

    final urgentCreator = UrgentAlertCreator();
    final reminderCreator = DueDateReminderCreator();
    final statusCreator = StatusUpdateCreator();

    _notifications.addAll([
      urgentCreator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-1',
          ticketId: 'FIX-101',
          title: 'Tiket High Urgency: Ruang Kelas 10-A',
          body: 'Proyektor kelas layar gelap dilaporkan oleh Pak Divi.',
          targetRoleLabel: 'Admin (Teknisi ICT)',
        ),
      ),
      reminderCreator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-2',
          ticketId: 'FIX-102',
          title: 'Pengingat Due Date SLA: FIX-102',
          body: 'Access Point Lab Komputer Lt. 3 mendekati batas waktu SLA.',
          targetRoleLabel: 'Admin (Teknisi ICT)',
        ),
      ),
      statusCreator.dispatchNotification(
        const NotificationPayload(
          id: 'ntf-3',
          ticketId: 'FIX-103',
          title: 'Tiket FIX-103 Selesai (Resolved)',
          body: 'Pak Luwis telah mengunggah foto bukti perbaikan printer.',
          targetRoleLabel: 'User (Guru / Staf)',
        ),
      ),
    ]);
  }
}
