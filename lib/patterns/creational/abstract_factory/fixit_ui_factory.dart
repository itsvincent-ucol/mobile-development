import 'package:flutter/material.dart';

import '../../../model/ticket_enums.dart';
import 'themed_components.dart';

abstract class FixItUiFactory {
  String get modeName;
  bool get isDark;

  ThemeData buildTheme();

  ThemedStatusBadge createStatusBadge(TicketStatus status);

  ThemedStatusBadge createUrgencyBadge(TicketUrgency urgency);

  ThemedSummaryCard createSummaryCard({
    required String title,
    required String value,
    required IconData icon,
  });

  ThemedAlertBanner createAlertBanner({
    required String title,
    required String message,
    required IconData icon,
    required bool isUrgent,
    VoidCallback? onTap,
  });
}
