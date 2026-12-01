import 'api_service_decorator.dart';

class _CachedEntry {
  final dynamic value;
  final DateTime expiresAt;

  const _CachedEntry(this.value, this.expiresAt);
}

class CachingApiDecorator extends ApiServiceDecorator {
  final Duration ttl;
  final Map<String, _CachedEntry> _cache = {};

  CachingApiDecorator(
    super.wrapped, {
    this.ttl = const Duration(minutes: 2),
  });

  @override
  Future<dynamic> getApiResponse(String endpoint) async {
    final now = DateTime.now();
    final existing = _cache[endpoint];
    if (existing != null && now.isBefore(existing.expiresAt)) {
      return existing.value;
    }
    final fresh = await super.getApiResponse(endpoint);
    _cache[endpoint] = _CachedEntry(fresh, now.add(ttl));
    return fresh;
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    final result = await super.postApiResponse(endpoint, data);
    _cache.clear();
    return result;
  }

  void invalidate(String endpoint) {
    _cache.remove(endpoint);
  }

  void clearCache() {
    _cache.clear();
  }
}
