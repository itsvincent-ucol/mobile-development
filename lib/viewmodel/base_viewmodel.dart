import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/fixit_event.dart';
import '../model/fixit_event_bus.dart';
import '../patterns/creational/singleton/session_manager.dart';
import '../state_machine/state_transition_log.dart';

abstract class BaseViewModel extends ChangeNotifier {
  final FixItSessionManager session;
  final FixItEventBus eventBus;
  final StateTransitionLog transitionLog;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _disposed = false;

  BaseViewModel({
    FixItSessionManager? session,
    FixItEventBus? eventBus,
    StateTransitionLog? transitionLog,
  })  : session = session ?? FixItSessionManager(),
        eventBus = eventBus ?? (session ?? FixItSessionManager()).eventBus,
        transitionLog = transitionLog ?? StateTransitionLog();

  bool get isDisposed => _disposed;
  int get activeSubscriptionCount => _subscriptions.length;

  void subscribe<T extends FixItEvent>(void Function(T event) handler) {
    final subscription = eventBus.on<T>().listen(handler);
    _subscriptions.add(subscription);
  }

  void trackSubscription(StreamSubscription<dynamic> subscription) {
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
