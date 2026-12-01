import 'package:flutter/material.dart';

import '../models/it_ticket.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../patterns/prototype/ticket_template.dart';
import '../viewmodels/template_catalog_viewmodel.dart';
import '../widgets/template_item_card.dart';
import 'report_ticket_page.dart';

class TemplateCatalogPage extends StatefulWidget {
  final FixItUiFactory uiFactory;

  const TemplateCatalogPage({
    super.key,
    required this.uiFactory,
  });

  @override
  State<TemplateCatalogPage> createState() => _TemplateCatalogPageState();
}

class _TemplateCatalogPageState extends State<TemplateCatalogPage> {
  final _viewModel = TemplateCatalogViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _useTemplate(TicketTemplate template) async {
    final cloned = _viewModel.cloneTemplate(template);

    final createdTicket = await Navigator.push<ItTicket>(
      context,
      MaterialPageRoute(
        builder: (context) => ReportTicketPage(
          uiFactory: widget.uiFactory,
          initialTitle: cloned.defaultTitle,
          initialLocation: cloned.defaultLocation,
          initialCategory: cloned.category,
          initialUrgency: cloned.urgency,
          initialDescription:
              '${cloned.defaultDescription}\nChecklist: ${cloned.initialChecklist.join(', ')}',
        ),
      ),
    );

    if (createdTicket != null && mounted) {
      Navigator.pop(context, createdTicket);
    }
  }

  @override
  Widget build(BuildContext context) {
    final templates = _viewModel.templates;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Template Tiket Berulang'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: templates.length,
        itemBuilder: (context, index) {
          final template = templates[index];
          return TemplateItemCard(
            template: template,
            uiFactory: widget.uiFactory,
            onUseTemplate: () => _useTemplate(template),
          );
        },
      ),
    );
  }
}
