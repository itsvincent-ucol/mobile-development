part of 'pages.dart';

class TemplateCatalogPage extends StatelessWidget {
  final FixItUiFactory uiFactory;

  const TemplateCatalogPage({
    super.key,
    required this.uiFactory,
  });

  Future<void> _useTemplate(
    BuildContext context,
    TemplateCatalogViewModel viewModel,
    TicketTemplate template,
  ) async {
    final cloned = viewModel.cloneTemplate(template);

    final createdTicket = await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(
          uiFactory: uiFactory,
          initialTitle: cloned.defaultTitle,
          initialLocation: cloned.defaultLocation,
          initialCategory: cloned.category,
          initialUrgency: cloned.urgency,
          initialDescription:
              '${cloned.defaultDescription}\nChecklist: ${cloned.initialChecklist.join(', ')}',
        ),
      ),
    );

    if (createdTicket != null && context.mounted) {
      Navigator.pop(context, createdTicket);
    }
  }

  Future<void> _openTemplateForm(
    BuildContext context,
    TemplateCatalogViewModel viewModel, {
    TicketTemplate? existing,
  }) async {
    final saved = await TemplateFormDialog.show(context, existing: existing);
    if (saved != null && context.mounted) {
      await viewModel.saveTemplate(saved);
    }
  }

  Future<void> _deleteTemplate(
    BuildContext context,
    TemplateCatalogViewModel viewModel,
    TicketTemplate template,
  ) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Hapus Template',
      details: ['Hapus template "${template.templateName}"?'],
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await viewModel.deleteTemplate(template.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TemplateCatalogViewModel>(
      builder: (context, viewModel, child) {
        final templates = viewModel.templates;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Template Tiket Berulang'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openTemplateForm(context, viewModel),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Template'),
          ),
          body: templates.isEmpty
              ? const Center(child: Text('Belum ada template tiket tersimpan.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    final template = templates[index];
                    return TemplateItemCard(
                      template: template,
                      uiFactory: uiFactory,
                      onUseTemplate: () =>
                          _useTemplate(context, viewModel, template),
                      onEditTemplate: () => _openTemplateForm(
                        context,
                        viewModel,
                        existing: template,
                      ),
                      onDeleteTemplate: () =>
                          _deleteTemplate(context, viewModel, template),
                    );
                  },
                ),
        );
      },
    );
  }
}
