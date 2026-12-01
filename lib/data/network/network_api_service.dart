import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../shared/shared.dart';
import '../app_exception.dart';
import 'base_api_service.dart';

class NetworkApiService implements BaseApiService {
  final http.Client _client;
  final String _baseUrl;
  final String _subUrl;

  NetworkApiService({
    http.Client? client,
    String? baseUrl,
    String? subUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? Const.baseUrl,
        _subUrl = subUrl ?? Const.subUrl;

  @override
  Future<dynamic> getApiResponse(String endpoint) async {
    try {
      final uri = Uri.https(_baseUrl, '$_subUrl$endpoint');
      final response = await _client
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(Const.networkTimeout);
      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw NoInternetException('Koneksi ke server habis waktu.');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    try {
      final uri = Uri.https(_baseUrl, '$_subUrl$endpoint');
      final body = data is String ? data : jsonEncode(data);
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(Const.networkTimeout);
      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw NoInternetException('Koneksi ke server habis waktu.');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }
  }

  dynamic _returnResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.body.isEmpty) {
          return <String, dynamic>{};
        }
        return jsonDecode(response.body);
      case 400:
        throw BadRequestException(response.body.toString());
      case 401:
      case 403:
        throw UnauthorizedException(response.body.toString());
      case 422:
        throw InvalidInputException(response.body.toString());
      case 404:
        throw FetchDataException('Resource tidak ditemukan (404).');
      case 500:
      default:
        throw FetchDataException(
          'Error dengan kode status ${response.statusCode}',
        );
    }
  }
}
