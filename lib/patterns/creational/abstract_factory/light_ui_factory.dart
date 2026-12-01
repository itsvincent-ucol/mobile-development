import 'package:flutter/material.dart';

import '../../../model/ticket_enums.dart';
import 'fixit_ui_factory.dart';
import 'themed_components.dart';

class LightFixItUiFactory implements FixItUiFactory {
  const LightFixItUiFactory();

  @override
  String get modeName => 'Light Mode';

  @override
  bool get isDark => false;

  @override
  ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1565C0),
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
      ),
    );
  }

  @override
  ThemedStatusBadge createStatusBadge(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return ThemedStatusBadge(
          label: status.displayName,
          backgroundColor: const Color(0xFFFFEBEE),
          foregroundColor: const Color(0xFFC62828),
          icon: Icons.fiber_new,
        );
      case TicketStatus.inProgress:
        return ThemedStatusBadge(
          label: status.displayName,
          backgroundColor: const Color(0xFFFFF8E1),
          foregroundColor: const Color(0xFFEF6C00),
          icon: Icons.build_circle,
        );
      case TicketStatus.resolved:
        return ThemedStatusBadge(
          label: status.displayName,
          backgroundColor: const Color(0xFFE8F5E9),
          foregroundColor: const Color(0xFF2E7D32),
          icon: Icons.check_circle,
        );
    }
  }

  @override
  ThemedStatusBadge createUrgencyBadge(TicketUrgency urgency) {
    switch (urgency) {
      case TicketUrgency.low:
        return ThemedStatusBadge(
          label: urgency.displayName,
          backgroundColor: const Color(0xFFE3F2FD),
          foregroundColor: const Color(0xFF1565C0),
        );
      case TicketUrgency.medium:
        return ThemedStatusBadge(
          label: urgency.displayName,
          backgroundColor: const Color(0xFFFFF3E0),
          foregroundColor: const Color(0xFFE65100),
        );
      case TicketUrgency.high:
        return ThemedStatusBadge(
          label: urgency.displayName,
          backgroundColor: const Color(0xFFFFCDD2),
          foregroundColor: const Color(0xFFB71C1C),
          icon: Icons.priority_high,
        );
    }
  }

  @override
  ThemedSummaryCard createSummaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return ThemedSummaryCard(
      title: title,
      value: value,
      icon: icon,
      cardColor: const Color(0xFFF5F8FF),
      accentColor: const Color(0xFF1565C0),
      textColor: const Color(0xFF102027),
    );
  }

  @override
  ThemedAlertBanner createAlertBanner({
    required String title,
    required String message,
    required IconData icon,
    required bool isUrgent,
    VoidCallback? onTap,
  }) {
    return ThemedAlertBanner(
      title: title,
      message: message,
      icon: icon,
      backgroundColor:
          isUrgent ? const Color(0xFFFFEBEE) : const Color(0xFFE3F2FD),
      borderColor:
          isUrgent ? const Color(0xFFEF9A9A) : const Color(0xFF90CAF9),
      contentColor:
          isUrgent ? const Color(0xFFB71C1C) : const Color(0xFF0D47A1),
      onTap: onTap,
    );
  }
}
