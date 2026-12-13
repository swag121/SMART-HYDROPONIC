import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  ApiException(this.message, [this.statusCode, this.body]);

  final String message;
  final int? statusCode;

  /// Isi respons yang sudah di-decode, dipakai untuk pesan validasi Laravel.
  final dynamic body;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = ApiConfig.baseUrl})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Map<String, String> _headers(String? token) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path, {Map<String, String>? query, String? token}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    try {
      final response = await _client
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException(
          'Server menolak permintaan (${response.statusCode})',
          response.statusCode,
          _decode(response.body),
        );
      }

      return jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  Future<dynamic> post(String path, {Object? body, String? token}) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .post(uri, headers: _headers(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          'Server menolak permintaan (${response.statusCode})',
          response.statusCode,
          _decode(response.body),
        );
      }

      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  
  Future<dynamic> put(String path, {Object? body, String? token}) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .put(uri, headers: _headers(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          'Server menolak permintaan (${response.statusCode})',
          response.statusCode,
          _decode(response.body),
        );
      }

      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  Future<dynamic> delete(String path, {String? token}) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .delete(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          'Server menolak permintaan (${response.statusCode})',
          response.statusCode,
          _decode(response.body),
        );
      }

      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
}
