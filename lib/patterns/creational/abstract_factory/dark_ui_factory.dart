import 'package:flutter/material.dart';

import '../../../model/ticket_enums.dart';
import 'fixit_ui_factory.dart';
import 'themed_components.dart';

class DarkFixItUiFactory implements FixItUiFactory {
  const DarkFixItUiFactory();

  @override
  String get modeName => 'Dark Mode';

  @override
  bool get isDark => true;

  @override
  ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF64B5F6),
        brightness: Brightness.dark,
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
          backgroundColor: const Color(0xFF5A1D22),
          foregroundColor: const Color(0xFFFFB4AB),
          icon: Icons.fiber_new,
        );
      case TicketStatus.inProgress:
        return ThemedStatusBadge(
          label: status.displayName,
          backgroundColor: const Color(0xFF4F3412),
          foregroundColor: const Color(0xFFFFCC80),
          icon: Icons.build_circle,
        );
      case TicketStatus.resolved:
        return ThemedStatusBadge(
          label: status.displayName,
          backgroundColor: const Color(0xFF1B4326),
          foregroundColor: const Color(0xFFA5D6A7),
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
          backgroundColor: const Color(0xFF163554),
          foregroundColor: const Color(0xFF90CAF9),
        );
      case TicketUrgency.medium:
        return ThemedStatusBadge(
          label: urgency.displayName,
          backgroundColor: const Color(0xFF4D2E10),
          foregroundColor: const Color(0xFFFFB74D),
        );
      case TicketUrgency.high:
        return ThemedStatusBadge(
          label: urgency.displayName,
          backgroundColor: const Color(0xFF69181D),
          foregroundColor: const Color(0xFFFF8A80),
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
      cardColor: const Color(0xFF1E2633),
      accentColor: const Color(0xFF90CAF9),
      textColor: const Color(0xFFE3F2FD),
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
          isUrgent ? const Color(0xFF4A1B1F) : const Color(0xFF172B44),
      borderColor:
          isUrgent ? const Color(0xFFE57373) : const Color(0xFF64B5F6),
      contentColor:
          isUrgent ? const Color(0xFFFFB4AB) : const Color(0xFFBBDEFB),
      onTap: onTap,
    );
  }
}
