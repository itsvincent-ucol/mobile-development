import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/fixit_event.dart';
import '../models/fixit_event_bus.dart';
import '../patterns/singleton/session_manager.dart';

abstract class BaseViewModel extends ChangeNotifier {
  final FixItSessionManager session;
  final FixItEventBus eventBus;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _disposed = false;

  BaseViewModel({
    FixItSessionManager? session,
    FixItEventBus? eventBus,
  })  : session = session ?? FixItSessionManager(),
        eventBus = eventBus ?? (session ?? FixItSessionManager()).eventBus;

  void subscribe<T extends FixItEvent>(void Function(T event) handler) {
    final subscription = eventBus.on<T>().listen(handler);
    _subscriptions.add(subscription);
  }

  void publish(FixItEvent event) {
    eventBus.publish(event);
  }

  void safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}
