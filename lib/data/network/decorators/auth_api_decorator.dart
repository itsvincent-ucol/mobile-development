import 'api_service_decorator.dart';

class AuthApiDecorator extends ApiServiceDecorator {
  final String Function() tokenProvider;

  const AuthApiDecorator(
    super.wrapped, {
    required this.tokenProvider,
  });

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) {
    final token = tokenProvider();
    if (data is Map<String, dynamic> && token.isNotEmpty) {
      final enriched = Map<String, dynamic>.from(data)
        ..putIfAbsent('auth_token', () => token);
      return super.postApiResponse(endpoint, enriched);
    }
    return super.postApiResponse(endpoint, data);
  }
}
