import '../model/fixit_event.dart';
import '../patterns/creational/prototype/ticket_template.dart';
import '../patterns/creational/singleton/session_manager.dart';

abstract class TemplateRepository {
  List<TicketTemplate> getTemplates();

  TicketTemplate? getById(String id);

  Future<void> saveTemplate(TicketTemplate template);

  Future<void> deleteTemplate(String id);
}

class FixItTemplateRepository implements TemplateRepository {
  final FixItSessionManager _session;

  FixItTemplateRepository({FixItSessionManager? session})
      : _session = session ?? FixItSessionManager();

  @override
  List<TicketTemplate> getTemplates() {
    return _session.templateRegistry.getAll();
  }

  @override
  TicketTemplate? getById(String id) {
    return _session.templateRegistry.getById(id);
  }

  @override
  Future<void> saveTemplate(TicketTemplate template) async {
    _session.registerTemplate(template);
    _session.eventBus.publish(TemplateChangedEvent());
  }

  @override
  Future<void> deleteTemplate(String id) async {
    _session.deleteTemplate(id);
    _session.eventBus.publish(TemplateChangedEvent());
  }
}
