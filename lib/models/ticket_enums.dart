import 'package:flutter/material.dart';

enum DeviceCategory {
  projector,
  networkWifi,
  computer,
  printer,
  audioSmartboard,
}

extension DeviceCategoryInfo on DeviceCategory {
  String get displayName {
    switch (this) {
      case DeviceCategory.projector:
        return 'Proyektor';
      case DeviceCategory.networkWifi:
        return 'Jaringan Wi-Fi';
      case DeviceCategory.computer:
        return 'Komputer / Lab';
      case DeviceCategory.printer:
        return 'Printer';
      case DeviceCategory.audioSmartboard:
        return 'Audio & Smartboard';
    }
  }

  IconData get icon {
    switch (this) {
      case DeviceCategory.projector:
        return Icons.videocam;
      case DeviceCategory.networkWifi:
        return Icons.wifi_off;
      case DeviceCategory.computer:
        return Icons.computer;
      case DeviceCategory.printer:
        return Icons.print;
      case DeviceCategory.audioSmartboard:
        return Icons.speaker;
    }
  }
}

enum TicketUrgency {
  low,
  medium,
  high,
}

extension TicketUrgencyInfo on TicketUrgency {
  String get displayName {
    switch (this) {
      case TicketUrgency.low:
        return 'Low';
      case TicketUrgency.medium:
        return 'Medium';
      case TicketUrgency.high:
        return 'High';
    }
  }

  Duration get slaWindow {
    switch (this) {
      case TicketUrgency.low:
        return const Duration(hours: 24);
      case TicketUrgency.medium:
        return const Duration(hours: 4);
      case TicketUrgency.high:
        return const Duration(minutes: 45);
    }
  }

  String get slaDescription {
    switch (this) {
      case TicketUrgency.low:
        return 'SLA 24 Jam';
      case TicketUrgency.medium:
        return 'SLA 4 Jam';
      case TicketUrgency.high:
        return 'SLA 45 Menit (Darurat)';
    }
  }
}

enum TicketStatus {
  open,
  inProgress,
  resolved,
}

extension TicketStatusInfo on TicketStatus {
  String get displayName {
    switch (this) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
    }
  }
}

enum PhotoSource {
  camera,
  gallery,
}

extension PhotoSourceInfo on PhotoSource {
  String get displayName {
    switch (this) {
      case PhotoSource.camera:
        return 'Kamera';
      case PhotoSource.gallery:
        return 'Galeri';
    }
  }
}
