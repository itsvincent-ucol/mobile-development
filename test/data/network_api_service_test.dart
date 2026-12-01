import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fixit/data/app_exception.dart';
import 'package:fixit/data/network/network_api_service.dart';
import 'package:fixit/data/response/api_response.dart';
import 'package:fixit/data/response/status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('NetworkApiService & AppException', () {
    test('returns decoded JSON on HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.fixit.test');
        return http.Response(jsonEncode({'ok': true, 'count': 3}), 200);
      });
      final service = NetworkApiService(
        client: client,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );

      final result = await service.getApiResponse('tickets');
      expect(result['ok'], isTrue);
      expect(result['count'], 3);
    });

    test('throws BadRequestException on HTTP 400', () async {
      final client = MockClient((_) async => http.Response('bad', 400));
      final service = NetworkApiService(
        client: client,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );

      expect(
        () => service.getApiResponse('tickets'),
        throwsA(isA<BadRequestException>()),
      );
    });

    test('throws UnauthorizedException on HTTP 401', () async {
      final client = MockClient((_) async => http.Response('unauth', 401));
      final service = NetworkApiService(
        client: client,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );

      expect(
        () => service.postApiResponse('login', {'email': 'a@b.com'}),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws FetchDataException on HTTP 500', () async {
      final client = MockClient((_) async => http.Response('err', 500));
      final service = NetworkApiService(
        client: client,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );

      expect(
        () => service.getApiResponse('tickets'),
        throwsA(isA<FetchDataException>()),
      );
    });

    test('throws NoInternetException on SocketException or TimeoutException',
        () async {
      final socketClient = MockClient(
        (_) async => throw const SocketException('offline'),
      );
      final timeoutClient = MockClient(
        (_) async => throw TimeoutException('timeout'),
      );

      final s1 = NetworkApiService(
        client: socketClient,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );
      final s2 = NetworkApiService(
        client: timeoutClient,
        baseUrl: 'api.fixit.test',
        subUrl: '/v1/',
      );

      expect(
        () => s1.getApiResponse('tickets'),
        throwsA(isA<NoInternetException>()),
      );
      expect(
        () => s2.getApiResponse('tickets'),
        throwsA(isA<NoInternetException>()),
      );
    });

    test('ApiResponse named constructors set correct status and payload', () {
      final idle = ApiResponse<String>.notStarted();
      final loading = ApiResponse<String>.loading();
      final completed = ApiResponse<String>.completed('OK');
      final error = ApiResponse<String>.error('Gagal');

      expect(idle.status, Status.notStarted);
      expect(loading.status, Status.loading);
      expect(completed.status, Status.completed);
      expect(completed.data, 'OK');
      expect(error.status, Status.error);
      expect(error.message, 'Gagal');
    });
  });
}
