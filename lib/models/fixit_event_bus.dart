import 'dart:async';

import 'fixit_event.dart';

class FixItEventBus {
  final StreamController<FixItEvent> _controller =
      StreamController<FixItEvent>.broadcast();

  Stream<FixItEvent> get stream => _controller.stream;

  void publish(FixItEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  Stream<T> on<T extends FixItEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  void dispose() {
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
