import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/patterns/creational/abstract_factory/dark_ui_factory.dart';
import 'package:fixit/patterns/creational/abstract_factory/light_ui_factory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Abstract Factory - FixItUiFactory', () {
    test('LightFixItUiFactory produces light theme and matching components',
        () {
      const factory = LightFixItUiFactory();
      final theme = factory.buildTheme();
      final badge = factory.createStatusBadge(TicketStatus.open);
      final urgencyBadge = factory.createUrgencyBadge(TicketUrgency.high);
      final card = factory.createSummaryCard(
        title: 'Tiket Open',
        value: '2',
        icon: Icons.inbox,
      );
      final banner = factory.createAlertBanner(
        title: 'Urgent',
        message: 'Pesan',
        icon: Icons.warning,
        isUrgent: true,
      );

      expect(factory.isDark, isFalse);
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
      expect(badge.label, 'Open');
      expect(urgencyBadge.label, 'High');
      expect(card.title, 'Tiket Open');
      expect(banner.title, 'Urgent');
    });

    test('DarkFixItUiFactory produces dark theme and distinct palette', () {
      const lightFactory = LightFixItUiFactory();
      const darkFactory = DarkFixItUiFactory();

      final lightTheme = lightFactory.buildTheme();
      final darkTheme = darkFactory.buildTheme();
      final lightCard = lightFactory.createSummaryCard(
        title: 'Resolved',
        value: '5',
        icon: Icons.check,
      );
      final darkCard = darkFactory.createSummaryCard(
        title: 'Resolved',
        value: '5',
        icon: Icons.check,
      );

      expect(darkFactory.isDark, isTrue);
      expect(lightTheme.brightness, Brightness.light);
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkCard.cardColor, isNot(lightCard.cardColor));
    });
  });
}
