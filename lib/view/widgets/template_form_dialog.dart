part of 'widgets.dart';

class TemplateFormDialog {
  static Future<TicketTemplate?> show(
    BuildContext context, {
    TicketTemplate? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.templateName ?? '');
    final titleCtrl = TextEditingController(text: existing?.defaultTitle ?? '');
    final locationCtrl =
        TextEditingController(text: existing?.defaultLocation ?? '');
    final descCtrl =
        TextEditingController(text: existing?.defaultDescription ?? '');
    var selectedCategory = existing?.category ?? DeviceCategory.projector;
    var selectedUrgency = existing?.urgency ?? TicketUrgency.medium;

    final result = await showDialog<TicketTemplate>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Tambah Template Baru' : 'Edit Template',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Template',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Nama template wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Judul Default Tiket',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Judul default wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: locationCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi Default',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Lokasi wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<DeviceCategory>(
                        initialValue: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Kategori Perangkat',
                          border: OutlineInputBorder(),
                        ),
                        items: DeviceCategory.values
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setLocalState(() => selectedCategory = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<TicketUrgency>(
                        initialValue: selectedUrgency,
                        decoration: const InputDecoration(
                          labelText: 'Tingkat Urgensi',
                          border: OutlineInputBorder(),
                        ),
                        items: TicketUrgency.values
                            .map(
                              (urg) => DropdownMenuItem(
                                value: urg,
                                child: Text(urg.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setLocalState(() => selectedUrgency = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Default',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Deskripsi wajib diisi'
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
                    final template = TicketTemplate(
                      id: existing?.id ??
                          'tpl-${DateTime.now().millisecondsSinceEpoch}',
                      templateName: nameCtrl.text.trim(),
                      defaultTitle: titleCtrl.text.trim(),
                      defaultLocation: locationCtrl.text.trim(),
                      category: selectedCategory,
                      urgency: selectedUrgency,
                      defaultDescription: descCtrl.text.trim(),
                      initialChecklist: existing?.initialChecklist ??
                          const ['Periksa kondisi daya dan kabel perangkat'],
                    );
                    Navigator.pop(dialogContext, template);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    titleCtrl.dispose();
    locationCtrl.dispose();
    descCtrl.dispose();
    return result;
  }
}
