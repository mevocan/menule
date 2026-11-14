import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Backend address, set at build time: `--dart-define=API_URL=http://10.0.2.2:8000` for a local emulator.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api.menule.mevlutcandag.com');

/// A refused request. [message] is always Turkish and ready to show.
class ApiException implements Exception {
  ApiException(this.status, this.message, [this.fields = const {}]);

  /// 0 when the server could not be reached.
  final int status;
  final String message;

  /// Laravel validation errors, first message per field.
  final Map<String, String> fields;

  bool get unauthorized => status == 401;

  @override
  String toString() => message;
}

/// The Menüle API with a Sanctum Bearer token. Every call returns decoded JSON (or null for 204).
class Api {
  Api(this.token);

  String? token;

  /// Called when the server answers 401: the token was revoked or expired.
  void Function()? onUnauthorized;

  Uri _uri(String path) => Uri.parse('$apiUrl/api$path');

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) => _send(() => http.get(_uri(path), headers: _headers));

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) => _send(() => http.post(
        _uri(path),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body ?? {}),
      ));

  Future<dynamic> put(String path, Map<String, dynamic> body) => _send(() => http.put(
        _uri(path),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ));

  Future<dynamic> delete(String path) => _send(() => http.delete(_uri(path), headers: _headers));

  /// Multipart upload. [files] maps a field name (`images[]`, `image`, `logo`) to local paths.
  Future<dynamic> upload(String path, String field, List<String> files) => _send(() async {
        final request = http.MultipartRequest('POST', _uri(path))..headers.addAll(_headers);
        for (final file in files) {
          request.files.add(await http.MultipartFile.fromPath(field, file));
        }
        return http.Response.fromStream(await request.send());
      }, timeout: const Duration(minutes: 2));

  Future<dynamic> _send(Future<http.Response> Function() call, {Duration timeout = const Duration(seconds: 30)}) async {
    http.Response response;
    try {
      response = await call().timeout(timeout);
    } on SocketException {
      throw ApiException(0, 'İnternet bağlantısı yok. Bağlantınızı kontrol edip tekrar deneyin.');
    } on TimeoutException {
      throw ApiException(0, 'Sunucu yanıt vermedi. Tekrar deneyin.');
    } on http.ClientException {
      throw ApiException(0, 'Sunucuya ulaşılamadı. Tekrar deneyin.');
    }

    final body = response.body.isEmpty ? null : _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return body;

    if (response.statusCode == 401) {
      onUnauthorized?.call();
      throw ApiException(401, 'Oturumunuz kapanmış. Tekrar giriş yapın.');
    }

    final fields = <String, String>{};
    String? message;
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map) {
        errors.forEach((key, value) {
          if (value is List && value.isNotEmpty) fields[key.toString().split('.').first] = value.first.toString();
        });
      }
      if (body['message'] is String) message = body['message'] as String;
    }

    throw ApiException(
      response.statusCode,
      fields.values.firstOrNull ?? _statusMessage(response.statusCode, message),
      fields,
    );
  }

  static dynamic _decode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  static String _statusMessage(int status, String? message) {
    if (status == 404) return 'Bulunamadı. Sayfayı yenileyin.';
    if (status == 413) return 'Dosya çok büyük.';
    if (status == 429) return 'Çok fazla deneme yaptınız. Bir dakika bekleyip tekrar deneyin.';
    if (status >= 500) return 'Sunucuda bir sorun oluştu. Biraz sonra tekrar deneyin.';
    return message ?? 'İstek tamamlanamadı. Tekrar deneyin.';
  }
}
