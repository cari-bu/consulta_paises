import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/pais.dart';

class PaisService {
  // Endpoint solicitado en el enunciado
  final String url = 'https://api.restcountries.com/countries/v5?limit=25';

  // Reemplaza este valor por la API Key que te entregó tu docente (si te dieron una)
  final String apiKey = 'rc_live_demo';

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      };

  // CONSULTA 1: Obtener la lista inicial de 25 países
  Future<List<Pais>> obtenerPaises() async {
    try {
      final response = await http.get(Uri.parse(url), headers: _headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final List<dynamic> lista = decoded['data']?['objects'] ?? [];
        return lista.map((item) => Pais.fromJson(item)).toList();
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('API Key inválida o sin autorización (Error ${response.statusCode}).');
      } else {
        throw Exception('Error del servidor al cargar países (Código ${response.statusCode}).');
      }
    } on SocketException {
      throw Exception('Sin conexión a internet. Verifica tu red e intenta nuevamente.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // CONSULTA 2: Buscar país por nombre
  Future<List<Pais>> buscarPaisPorNombre(String nombre) async {
    final consulta = Uri.encodeComponent(nombre.trim());
    final searchUrl = 'https://restcountries.com';

    try {
      final response = await http.get(Uri.parse(searchUrl), headers: _headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final List<dynamic> lista = decoded['data']?['objects'] ?? [];

        if (lista.isEmpty) {
          throw Exception('No se encontró ningún país con el nombre "$nombre".');
        }
        return lista.map((item) => Pais.fromJson(item)).toList();
      } else if (response.statusCode == 404) {
        throw Exception('No se encontró el país "$nombre".');
      } else {
        throw Exception('Error al buscar el país (Código ${response.statusCode}).');
      }
    } on SocketException {
      throw Exception('Error de conexión. Revisa tu acceso a internet.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}
