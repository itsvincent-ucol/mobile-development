part of 'widgets.dart';

class EditProfileDialog {
  static Future<Map<String, String>?> show(
    BuildContext context, {
    required UserAccount account,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: account.name);
    final phoneCtrl = TextEditingController(text: account.phone);
    final deptCtrl = TextEditingController(text: account.department);

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profil Pengguna'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Telepon / WA',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().length < 8
                        ? 'Nomor telepon minimal 8 digit'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: deptCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Unit / Ruangan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Unit/ruangan wajib diisi'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                Navigator.pop(dialogContext, {
                  'name': nameCtrl.text.trim(),
                  'phone': phoneCtrl.text.trim(),
                  'department': deptCtrl.text.trim(),
                });
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    deptCtrl.dispose();
    return result;
  }
}
