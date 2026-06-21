import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import 'api_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Singleton HTTP client for all GharSacho API communication.
///
/// Features:
/// - Automatic Bearer token injection
/// - JSON request/response handling
/// - Multipart file uploads with explicit MIME types
/// - Centralized error handling (401 → logout)
/// - Pagination query parameter helpers
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final http.Client _client = http.Client();

  /// Callback to trigger logout when a 401 is received.
  /// Set this from your app's main widget/navigator.
  VoidCallback? onUnauthorized;

  // ── Core request headers ─────────────────────────────────────────────────

  Future<Map<String, String>> _buildHeaders({bool isJson = true}) async {
    final headers = <String, String>{};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    headers['Accept'] = 'application/json';

    final token = await TokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  // ── Response processing ──────────────────────────────────────────────────

  Map<String, dynamic> _processResponse(http.Response response) {
    final Map<String, dynamic> body;
    try {
      body = json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = {'status': 'error', 'message': response.body};
    }

    switch (response.statusCode) {
      case 200:
      case 201:
        return body;
      case 400:
        throw ValidationException(
          body['message'] as String? ?? 'Validation failed.',
          errors: body['errors'] as Map<String, dynamic>?,
        );
      case 401:
        onUnauthorized?.call();
        throw UnauthorizedException(
          body['message'] as String? ?? 'Session expired.',
        );
      case 403:
        throw ForbiddenException(
          body['message'] as String? ?? 'Access denied.',
        );
      case 404:
        throw ApiException(
          body['message'] as String? ?? 'Resource not found.',
          statusCode: 404,
        );
      case 429:
        throw ApiException(
          body['message'] as String? ?? 'Too many requests. Please wait.',
          statusCode: 429,
        );
      default:
        if (response.statusCode >= 500) {
          throw ServerException(
            body['message'] as String? ?? 'Server error.',
          );
        }
        throw ApiException(
          body['message'] as String? ?? 'Unexpected error.',
          statusCode: response.statusCode,
        );
    }
  }

  // ── HTTP methods ─────────────────────────────────────────────────────────

  /// GET request.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final headers = await _buildHeaders();
      final response = await _client
          .get(_buildUri(path, queryParams), headers: headers)
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  /// POST request with JSON body.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    try {
      final headers = await _buildHeaders();
      final response = await _client
          .post(
            _buildUri(path, queryParams),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  /// PUT request with JSON body.
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _buildHeaders();
      final response = await _client
          .put(
            _buildUri(path),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  /// PATCH request with JSON body.
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _buildHeaders();
      final response = await _client
          .patch(
            _buildUri(path),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  /// DELETE request.
  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _buildHeaders();
      final request = http.Request('DELETE', _buildUri(path));
      request.headers.addAll(headers);
      if (body != null) {
        request.body = json.encode(body);
      }
      final streamedResponse = await _client.send(request).timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  /// Multipart POST request for file uploads.
  ///
  /// [files] is a map of field names to file paths.
  /// [fields] is a map of form field names to string values.
  /// [mimeType] must be explicitly set per the mobile readiness review
  /// (e.g., 'image/jpeg', 'image/png', 'application/pdf').
  Future<Map<String, dynamic>> uploadMultipart(
    String path, {
    required Map<String, String> files,
    Map<String, String>? fields,
    String method = 'POST',
  }) async {
    try {
      final uri = _buildUri(path);
      final request = http.MultipartRequest(method, uri);

      // Add auth header
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add text fields
      if (fields != null) {
        request.fields.addAll(fields);
      }

      // Add files with explicit MIME type detection
      for (final entry in files.entries) {
        final filePath = entry.value;
        final file = File(filePath);
        final fileName = file.path.split('/').last.toLowerCase();

        // Determine MIME type — must be explicit per mobile readiness review
        String mimeType;
        if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg')) {
          mimeType = 'image/jpeg';
        } else if (fileName.endsWith('.png')) {
          mimeType = 'image/png';
        } else if (fileName.endsWith('.pdf')) {
          mimeType = 'application/pdf';
        } else {
          mimeType = 'application/octet-stream';
        }

        final mimeTypeParts = mimeType.split('/');
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            filePath,
            contentType: MediaType(mimeTypeParts[0], mimeTypeParts[1]),
          ),
        );
      }

      final streamedResponse = await _client.send(request).timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  // ── Pagination helpers ───────────────────────────────────────────────────

  /// Build standard pagination query params.
  static Map<String, String> paginationParams({
    int page = 1,
    int limit = 20,
    String? search,
    String? sortBy,
    String? sortOrder,
    Map<String, String>? extra,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (sortBy != null) params['sortBy'] = sortBy;
    if (sortOrder != null) params['sortOrder'] = sortOrder;
    if (extra != null) params.addAll(extra);
    return params;
  }
}
