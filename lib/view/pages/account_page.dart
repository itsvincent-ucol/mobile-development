part of 'pages.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _editProfile(
    BuildContext context,
    AccountViewModel viewModel,
    UserAccount account,
  ) async {
    final updated = await EditProfileDialog.show(context, account: account);
    if (updated != null && context.mounted) {
      await viewModel.updateProfile(
        name: updated['name']!,
        phone: updated['phone']!,
        department: updated['department']!,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil pengguna diperbarui.')),
        );
      }
    }
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AccountViewModel viewModel,
    UserAccount account,
  ) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Konfirmasi Logout',
      details: ['Keluar dari akun ${account.name} (${account.email})?'],
      confirmLabel: 'Logout',
      isDestructive: true,
    );

    if (confirmed && context.mounted) {
      Navigator.pop(context);
      await viewModel.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountViewModel>(
      builder: (context, viewModel, child) {
        final account = viewModel.activeAccount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil & Sesi Akun'),
            actions: [
              IconButton(
                tooltip: 'Edit Profil',
                onPressed: () => _editProfile(context, viewModel, account),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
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
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  title: const Text('Simulasi Gangguan Jaringan'),
                  subtitle: const Text(
                    'Aktifkan untuk menguji state error & retry pada pengambilan data',
                  ),
                  value: viewModel.simulateNetworkError,
                  onChanged: viewModel.toggleSimulateNetworkError,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _confirmLogout(context, viewModel, account),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout & Ganti Akun'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
