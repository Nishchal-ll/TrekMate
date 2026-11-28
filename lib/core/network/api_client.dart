import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../state/app_session.dart';

/// Structured response returned by write/auth API operations.
class ApiActionResult {
  final bool success;
  final String message;

  const ApiActionResult({
    required this.success,
    required this.message,
  });
}

/// Low-level HTTP client handling host selection, headers, timeouts, and JSON decoding.
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final http.Client _client = http.Client();
  final Duration timeout = const Duration(seconds: 8);
  bool _hostValidated = false;

  Map<String, String> get headers {
    final session = AppSession();
    final map = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Accept-Language': session.locale,
    };
    final token = session.token;
    if (token != null && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }

  /// Ensures [ApiConstants.activeHost] points to a reachable host.
  Future<void> ensureWorkingHost() async {
    if (_hostValidated) return;
    for (final host in ApiConstants.candidateHosts) {
      try {
        final checkUrl = Uri.parse('$host/api/v1/destinations');
        final res = await _client.get(checkUrl, headers: headers).timeout(timeout);
        if (res.statusCode == 200) {
          ApiConstants.activeHost = host;
          _hostValidated = true;
          debugPrint('ApiClient: Connected to $host');
          return;
        }
      } catch (_) {
        // Try next candidate host
      }
    }
  }

  Uri buildUri(String path, [Map<String, String>? queryParams]) {
    final baseUri = Uri.parse('${ApiConstants.baseUrl}$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return baseUri.replace(queryParameters: queryParams);
    }
    return baseUri;
  }

  /// Performs a GET request and returns the raw HTTP response.
  Future<http.Response> getRaw(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    await ensureWorkingHost();
    return _client
        .get(buildUri(path, queryParams), headers: headers)
        .timeout(timeout);
  }

  /// Performs a GET request and returns the decoded JSON map on HTTP 200, or null.
  Future<Map<String, dynamic>?> getJson(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    final response = await getRaw(path, queryParams: queryParams);
    if (response.statusCode == 200) {
      return tryDecodeMap(response.body);
    }
    return null;
  }

  /// Performs a POST request and returns the raw HTTP response.
  Future<http.Response> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    await ensureWorkingHost();
    return _client
        .post(buildUri(path), headers: headers, body: json.encode(body))
        .timeout(timeout);
  }

  /// Performs a PUT request and returns the raw HTTP response.
  Future<http.Response> putJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    await ensureWorkingHost();
    return _client
        .put(buildUri(path), headers: headers, body: json.encode(body))
        .timeout(timeout);
  }

  /// Uploads a file via multipart/form-data POST (e.g. profile avatar).
  Future<http.Response> postMultipartFile(
    String path, {
    required String fieldName,
    required String filePath,
  }) async {
    await ensureWorkingHost();
    final request = http.MultipartRequest('POST', buildUri(path));
    final h = Map<String, String>.from(headers);
    h.remove('Content-Type');
    request.headers.addAll(h);
    request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    final streamed = await _client.send(request).timeout(timeout);
    return http.Response.fromStream(streamed);
  }

  Map<String, dynamic>? tryDecodeMap(String body) {
    try {
      final decoded = json.decode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  String? extractErrorMessage(Map<String, dynamic>? decoded) {
    if (decoded == null) return null;
    if (decoded['errors'] is Map) {
      final errors = decoded['errors'] as Map;
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
      }
    }
    return decoded['message']?.toString();
  }
}
