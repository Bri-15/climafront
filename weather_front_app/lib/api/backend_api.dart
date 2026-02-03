import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/geocode.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => "ApiException: $message";
}

class BackendApi {
  // 🔁 Cambia esta IP si es necesario
  // PC + celular en la misma red
  final String baseUrl = "http://172.18.70.226:8080";

  /* ===================== WEATHER ===================== */

  /// GET /weather?lat=...&lon=...
  Future<Weather> getWeather(double lat, double lon) async {
    final url = Uri.parse("$baseUrl/weather?lat=$lat&lon=$lon");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return Weather.fromJson(jsonDecode(response.body));
      }

      // ---- Errores 4xx ----
      if (response.statusCode == 400) {
        throw ApiException("Parámetros inválidos (lat / lon).");
      }
      if (response.statusCode == 404) {
        throw ApiException("Recurso de clima no encontrado.");
      }

      // ---- Errores 5xx ----
      if (response.statusCode >= 500) {
        throw ApiException(
          "Error del servidor (${response.statusCode}). Intenta más tarde.",
        );
      }

      throw ApiException("Error inesperado (${response.statusCode}).");
    } on SocketException {
      throw ApiException("Sin conexión a internet.");
    } on TimeoutException {
      throw ApiException("La solicitud tardó demasiado (timeout).");
    } catch (e) {
      throw ApiException("Error inesperado: $e");
    }
  }

  /* ===================== GEOCODE ===================== */

  /// GET /geocode?city=Cuenca
  Future<GeoCode> getGeoCode(String city) async {
    final url = Uri.parse("$baseUrl/geocode?city=${Uri.encodeComponent(city)}");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return GeoCode.fromJson(jsonDecode(response.body));
      }

      // ---- Errores 4xx ----
      if (response.statusCode == 400) {
        throw ApiException("Debes enviar una ciudad válida.");
      }
      if (response.statusCode == 404) {
        throw ApiException("Ciudad no encontrada.");
      }

      // ---- Errores 5xx ----
      if (response.statusCode >= 500) {
        throw ApiException(
          "Error del servidor (${response.statusCode}). Intenta más tarde.",
        );
      }

      throw ApiException("Error inesperado (${response.statusCode}).");
    } on SocketException {
      throw ApiException("Sin conexión a internet.");
    } on TimeoutException {
      throw ApiException("La solicitud tardó demasiado (timeout).");
    } catch (e) {
      throw ApiException("Error inesperado: $e");
    }
  }
}
