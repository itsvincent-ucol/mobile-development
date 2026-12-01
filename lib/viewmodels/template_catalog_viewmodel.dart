import '../patterns/prototype/ticket_template.dart';
import 'base_viewmodel.dart';

class TemplateCatalogViewModel extends BaseViewModel {
  TemplateCatalogViewModel({
    super.session,
    super.eventBus,
  });

  List<TicketTemplate> get templates => session.templateRegistry.getAll();

  TicketTemplate cloneTemplate(TicketTemplate template) {
    return session.templateRegistry.getById(template.id) ?? template.clone();
  }
}
