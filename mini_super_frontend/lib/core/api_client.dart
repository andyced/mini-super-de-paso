import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/api_config.dart';
import '../services/auth_service.dart';

class ApiClient {
  String _cacheKey(String endpoint) => 'cache_$endpoint';

  Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();

    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> _guardarCache(String endpoint, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey(endpoint), jsonEncode(data));
  }

  Future<dynamic> _leerCache(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey(endpoint));

    if (cached != null) {
      return jsonDecode(cached);
    }

    throw Exception(
      'No hay conexión y no existen datos guardados para este módulo.',
    );
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.body.isEmpty) return {};

    try {
      return jsonDecode(response.body);
    } catch (_) {
      return response.body;
    }
  }

  void _validarRespuesta(http.Response response, dynamic decoded) {
    if (response.statusCode >= 400) {
      if (decoded is Map) {
        throw Exception(
          decoded['message'] ??
              decoded['mensaje'] ??
              decoded['error'] ??
              'Error en la solicitud',
        );
      }

      throw Exception('Error en la solicitud');
    }
  }

  Future<dynamic> get(String endpoint) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 8));

      final decoded = _decodeResponse(response);
      _validarRespuesta(response, decoded);

      await _guardarCache(endpoint, decoded);
      return decoded;
    } on SocketException {
      return await _leerCache(endpoint);
    } catch (e) {
      if (kDebugMode) {
        print('GET $endpoint falló: $e');
      }

      return await _leerCache(endpoint);
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}$endpoint'),
          headers: await _headers(),
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 12));

    final decoded = _decodeResponse(response);
    _validarRespuesta(response, decoded);

    return decoded;
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}$endpoint'),
          headers: await _headers(),
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 12));

    final decoded = _decodeResponse(response);
    _validarRespuesta(response, decoded);

    return decoded;
  }

  Future<dynamic> delete(String endpoint) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.baseUrl}$endpoint'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 12));

    final decoded = _decodeResponse(response);
    _validarRespuesta(response, decoded);

    return decoded;
  }

  Future<void> openPdf(String endpoint) async {
    final token = await AuthService.getToken();

    String url = '${ApiConfig.baseUrl}$endpoint';

    if (token != null) {
      url = '$url?token=$token';
    }

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw Exception('No se pudo abrir el PDF.');
    }
  }
}
