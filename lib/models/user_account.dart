enum UserRole {
  user,
  admin,
}

extension UserRoleLabel on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'User (Guru / Staf)';
      case UserRole.admin:
        return 'Admin (Teknisi ICT)';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.user:
        return 'User';
      case UserRole.admin:
        return 'Admin';
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.user:
        return [
          'Konsultasi mandiri dengan AI Smart Diagnosis',
          'Buat tiket laporan kerusakan dengan maks. 3 foto',
          'Gunakan template tiket berulang',
          'Pantau progres perbaikan & kirim pesan ke teknisi',
        ];
      case UserRole.admin:
        return [
          'Terima notifikasi real-time & peringatan High Urgency',
          'Ambil tugas perbaikan (ubah status ke In Progress)',
          'Selesaikan tiket dengan foto bukti & catatan diagnosis',
          'Pantau pengingat SLA due date & statistik layanan ICT',
        ];
    }
  }
}

class UserAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final UserRole role;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.role,
  });

  UserAccount copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? department,
    UserRole? role,
  }) {
    return UserAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      role: role ?? this.role,
    );
  }
}
