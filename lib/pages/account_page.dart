import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../viewmodels/account_viewmodel.dart';
import '../widgets/role_permissions_card.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _viewModel = AccountViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout(UserAccount account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: Text('Keluar dari akun ${account.name} (${account.email})?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context);
      _viewModel.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = _viewModel.activeAccount;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Sesi Akun')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        child: Icon(
                          account.role == UserRole.user
                              ? Icons.school
                              : Icons.engineering,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.name,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(account.role.displayName),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email Sekolah'),
                    subtitle: Text(account.email),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Nomor HP / WhatsApp'),
                    subtitle: Text(account.phone),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.meeting_room_outlined),
                    title: const Text('Unit / Ruangan'),
                    subtitle: Text(account.department),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          RolePermissionsCard(role: account.role),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _confirmLogout(account),
              icon: const Icon(Icons.logout),
              label: const Text('Logout & Ganti Akun'),
            ),
          ),
        ],
      ),
    );
  }
}
