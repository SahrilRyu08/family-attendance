
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final String? errorCode;
  final int? statusCode;

  const ApiException({
    required this.message,
    this.errorCode,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  String? _accessToken;

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_accessToken != null)
        'Authorization': 'Bearer $_accessToken',
    };
  }

  Future<dynamic> get(String endpoint) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

    final response = await _client.get(
      uri,
      headers: _headers,
    );

    return _handleResponse(response);
  }

  Future<dynamic> post(
      String endpoint, {
        Map<String, dynamic>? body,
      }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> put(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    final response = await _client.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<dynamic> delete(String endpoint) async {
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _headers,
    );

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode == 204) {
      return null;
    }

    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw ApiException(
        message: 'Invalid response from server',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true) {
        return decoded['data'];
      }

      throw ApiException(
        message: 'Unexpected API response',
        statusCode: response.statusCode,
      );
    }

    final error = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};

    throw ApiException(
      message: error['message']?.toString() ??
          'Request failed',
      errorCode: error['errorCode']?.toString(),
      statusCode: response.statusCode,
    );
  }

  void dispose() {
    _client.close();
  }

}


