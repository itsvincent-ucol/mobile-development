import 'api_service_decorator.dart';

class ApiLogEntry {
  final String method;
  final String endpoint;
  final int durationMs;
  final bool succeeded;
  final DateTime timestamp;

  const ApiLogEntry({
    required this.method,
    required this.endpoint,
    required this.durationMs,
    required this.succeeded,
    required this.timestamp,
  });
}

class LoggingApiDecorator extends ApiServiceDecorator {
  final List<ApiLogEntry> logs = [];

  LoggingApiDecorator(super.wrapped);

  @override
  Future<dynamic> getApiResponse(String endpoint) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await super.getApiResponse(endpoint);
      stopwatch.stop();
      logs.add(
        ApiLogEntry(
          method: 'GET',
          endpoint: endpoint,
          durationMs: stopwatch.elapsedMilliseconds,
          succeeded: true,
          timestamp: DateTime.now(),
        ),
      );
      return result;
    } catch (_) {
      stopwatch.stop();
      logs.add(
        ApiLogEntry(
          method: 'GET',
          endpoint: endpoint,
          durationMs: stopwatch.elapsedMilliseconds,
          succeeded: false,
          timestamp: DateTime.now(),
        ),
      );
      rethrow;
    }
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await super.postApiResponse(endpoint, data);
      stopwatch.stop();
      logs.add(
        ApiLogEntry(
          method: 'POST',
          endpoint: endpoint,
          durationMs: stopwatch.elapsedMilliseconds,
          succeeded: true,
          timestamp: DateTime.now(),
        ),
      );
      return result;
    } catch (_) {
      stopwatch.stop();
      logs.add(
        ApiLogEntry(
          method: 'POST',
          endpoint: endpoint,
          durationMs: stopwatch.elapsedMilliseconds,
          succeeded: false,
          timestamp: DateTime.now(),
        ),
      );
      rethrow;
    }
  }
}
