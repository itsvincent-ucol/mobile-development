import '../../models/ticket_enums.dart';
import 'cloneable.dart';

class TicketTemplate implements Cloneable<TicketTemplate> {
  final String id;
  final String templateName;
  final String defaultTitle;
  final String defaultLocation;
  final DeviceCategory category;
  final TicketUrgency urgency;
  final String defaultDescription;
  final List<String> initialChecklist;

  TicketTemplate({
    required this.id,
    required this.templateName,
    required this.defaultTitle,
    required this.defaultLocation,
    required this.category,
    required this.urgency,
    required this.defaultDescription,
    required this.initialChecklist,
  });

  @override
  TicketTemplate clone() {
    return TicketTemplate(
      id: id,
      templateName: templateName,
      defaultTitle: defaultTitle,
      defaultLocation: defaultLocation,
      category: category,
      urgency: urgency,
      defaultDescription: defaultDescription,
      initialChecklist: List<String>.from(initialChecklist),
    );
  }

  TicketTemplate copyWith({
    String? id,
    String? templateName,
    String? defaultTitle,
    String? defaultLocation,
    DeviceCategory? category,
    TicketUrgency? urgency,
    String? defaultDescription,
    List<String>? initialChecklist,
  }) {
    return TicketTemplate(
      id: id ?? this.id,
      templateName: templateName ?? this.templateName,
      defaultTitle: defaultTitle ?? this.defaultTitle,
      defaultLocation: defaultLocation ?? this.defaultLocation,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      defaultDescription: defaultDescription ?? this.defaultDescription,
      initialChecklist:
          initialChecklist ?? List<String>.from(this.initialChecklist),
    );
  }
}
