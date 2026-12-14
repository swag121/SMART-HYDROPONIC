import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/preview_mode.dart';

class ApiException implements Exception {
  ApiException(this.message, [this.statusCode, this.body]);

  final String message;
  final int? statusCode;

  /// Isi respons yang sudah di-decode, dipakai untuk pesan validasi Laravel.
  final dynamic body;

  @override
  String toString() => message;
}

/// Dilempar saat aksi tulis dicoba dari galeri UI Preview.
///
/// Turunan [ApiException] supaya layar yang sudah menangani galat API
/// menampilkan pesan ini apa adanya, bukan "tidak dapat terhubung".
class PreviewWriteBlocked extends ApiException {
  PreviewWriteBlocked(String method, String path)
      : method = method,
        path = path,
        super('Mode pratinjau: aksi tulis diblokir ($method $path)');

  final String method;
  final String path;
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
    } catch (error) {
      // Tanpa log ini, kegagalan jaringan/jaringan salah URL jadi tidak terlihat.
      debugPrint('API ${uri.path} gagal: $error');
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  Future<dynamic> post(String path, {Object? body, String? token}) async {
    _blockInPreview('POST', path);
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .post(uri, headers: _headers(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));

      // 202 = perintah kontrol masuk antrean (belum dieksekusi perangkat).
      if (![200, 201, 202].contains(response.statusCode)) {
        throw ApiException(
          'Server menolak permintaan (${response.statusCode})',
          response.statusCode,
          _decode(response.body),
        );
      }

      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } catch (error) {
      // Tanpa log ini, kegagalan jaringan/jaringan salah URL jadi tidak terlihat.
      debugPrint('API ${uri.path} gagal: $error');
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  Future<dynamic> put(String path, {Object? body, String? token}) async {
    _blockInPreview('PUT', path);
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
    } catch (error) {
      // Tanpa log ini, kegagalan jaringan/jaringan salah URL jadi tidak terlihat.
      debugPrint('API ${uri.path} gagal: $error');
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  Future<dynamic> delete(String path, {String? token}) async {
    _blockInPreview('DELETE', path);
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
    } catch (error) {
      // Tanpa log ini, kegagalan jaringan/jaringan salah URL jadi tidak terlihat.
      debugPrint('API ${uri.path} gagal: $error');
      throw ApiException('Tidak dapat terhubung ke server');
    }
  }

  /// Gerbang tunggal untuk semua request tulis.
  ///
  /// Dipanggil sebelum `try`, jadi galatnya tetap [PreviewWriteBlocked] dan
  /// tidak berubah menjadi "Tidak dapat terhubung ke server", dan tidak ada
  /// request yang dibuat.
  void _blockInPreview(String method, String path) {
    if (PreviewMode.isActive) throw PreviewWriteBlocked(method, path);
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
