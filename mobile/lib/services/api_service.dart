import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobile/services/auth_service.dart';
import '../models/estacion.dart';

class ApiService {
  final String baseUrl = "http://localhost:8000";

  Future<List<Estacion>> fetchEstaciones() async {
    final response = await http.get(Uri.parse('$baseUrl/estaciones'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((e) => Estacion.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar estaciones');
    }
  }
  
  Future<bool> crearEstacion(String nombre, String ubicacion) async {
  final token = await AuthService().getToken();
  final response = await http.post(
    Uri.parse('$baseUrl/estaciones/'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({'nombre': nombre, 'ubicacion': ubicacion}),
  );
  return response.statusCode == 200;
}
}


