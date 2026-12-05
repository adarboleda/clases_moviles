import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_config.dart';
import '../../domain/errores/tienda_exception.dart';

//cliente HTTP comun para todas las fuentes de datos.
//si hay sesion, envia el token en la cabecera Authorization
class ApiCliente {
  final String baseUrl;
  final http.Client _http;
  String? token;

  ApiCliente({String? baseUrl, http.Client? cliente})
    : baseUrl = baseUrl ?? ApiConfig.baseUrl,
      _http = cliente ?? http.Client();

  Map<String, String> get _cabeceras => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String ruta) => Uri.parse('$baseUrl$ruta');

  Future<dynamic> get(String ruta) =>
      _enviar(() => _http.get(_uri(ruta), headers: _cabeceras));

  Future<dynamic> post(String ruta, [Map<String, dynamic>? cuerpo]) => _enviar(
    () => _http.post(
      _uri(ruta),
      headers: _cabeceras,
      body: jsonEncode(cuerpo ?? {}),
    ),
  );

  Future<dynamic> delete(String ruta) =>
      _enviar(() => _http.delete(_uri(ruta), headers: _cabeceras));

  //convierte una ruta relativa de la API (por ejemplo /productos/a/1.webp) en una URL completa
  String urlCompleta(String ruta) {
    if (ruta.isEmpty || ruta.startsWith('http')) return ruta;
    return '$baseUrl$ruta';
  }

  Future<dynamic> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response respuesta;
    try {
      respuesta = await peticion().timeout(const Duration(seconds: 12));
    } catch (_) {
      throw ConexionException(
        'No se pudo conectar con la tienda ($baseUrl). '
        'Revisa que la API esté encendida.',
      );
    }

    dynamic cuerpo;
    try {
      cuerpo = respuesta.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      cuerpo = null;
    }

    final codigo = respuesta.statusCode;
    if (codigo >= 200 && codigo < 300) return cuerpo;

    //la API responde los errores como {"mensaje": "..."}
    final mensaje = cuerpo is Map && cuerpo['mensaje'] is String
        ? cuerpo['mensaje'] as String
        : 'La API respondió con el código $codigo';
    if (codigo == 401) throw SesionExpiradaException(mensaje);
    if (codigo >= 400 && codigo < 500) throw ReglaNegocioException(mensaje);
    throw TiendaException(mensaje);
  }
}
