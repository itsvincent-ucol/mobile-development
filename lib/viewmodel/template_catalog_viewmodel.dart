import '../model/fixit_event.dart';
import '../patterns/creational/prototype/ticket_template.dart';
import '../repository/template_repository.dart';
import 'base_viewmodel.dart';

class TemplateCatalogViewModel extends BaseViewModel {
  final TemplateRepository _repository;

  TemplateCatalogViewModel({
    TemplateRepository? repository,
    super.session,
    super.eventBus,
  }) : _repository = repository ?? FixItTemplateRepository() {
    subscribe<TemplateChangedEvent>((_) => safeNotify());
  }

  List<TicketTemplate> get templates => _repository.getTemplates();

  TicketTemplate cloneTemplate(TicketTemplate template) {
    return _repository.getById(template.id) ?? template.clone();
  }

  Future<void> saveTemplate(TicketTemplate template) async {
    await _repository.saveTemplate(template);
    safeNotify();
  }

  Future<void> deleteTemplate(String templateId) async {
    await _repository.deleteTemplate(templateId);
    safeNotify();
  }
}
