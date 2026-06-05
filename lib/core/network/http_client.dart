import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../error/failures.dart';

class HttpClient {
  final String baseUrl = 'http://52.20.6.249:8080';
  final http.Client _client = http.Client();

  String? _authToken;

  void setToken(String token) {
    _authToken = token;
  }

  void clearToken() {
    _authToken = null;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<dynamic> get(String endpoint) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl$endpoint'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } on Failure {
      rethrow;
    } on SocketException {
      throw ConnectionFailure('Sin conexión a internet.');
    } catch (e) {
      throw ServerFailure('Error de servidor: $e');
    }
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } on Failure {
      rethrow;
    } on SocketException {
      throw ConnectionFailure('Sin conexión a internet.');
    } catch (e) {
      throw ServerFailure('Error de servidor: $e');
    }
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } on Failure {
      rethrow;
    } on SocketException {
      throw ConnectionFailure('Sin conexión a internet.');
    } catch (e) {
      throw ServerFailure('Error de servidor: $e');
    }
  }

  Future<dynamic> delete(String endpoint) async {
    try {
      final response = await _client
          .delete(Uri.parse('$baseUrl$endpoint'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } on Failure {
      rethrow;
    } on SocketException {
      throw ConnectionFailure('Sin conexión a internet.');
    } catch (e) {
      throw ServerFailure('Error de servidor: $e');
    }
  }

  dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw AuthFailure('Credenciales inválidas o no autorizado.');
    } else {
      String errorMessage = 'Error en la petición.';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData['message'] != null) {
          errorMessage = errorData['message'];
        }
      } catch (_) {}
      throw ServerFailure(errorMessage);
    }
  }
}
