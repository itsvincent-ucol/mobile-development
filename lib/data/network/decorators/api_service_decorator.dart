import '../base_api_service.dart';

abstract class ApiServiceDecorator implements BaseApiService {
  final BaseApiService wrapped;

  const ApiServiceDecorator(this.wrapped);

  @override
  Future<dynamic> getApiResponse(String endpoint) {
    return wrapped.getApiResponse(endpoint);
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) {
    return wrapped.postApiResponse(endpoint, data);
  }
}
