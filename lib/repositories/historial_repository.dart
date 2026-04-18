import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/historial_clinico.dart';

// Repositorio que maneja todas las llamadas HTTP al servidor Node.js
// El servidor Node.js es el que se comunica con MongoDB Atlas
class HistorialRepository {
  // 10.0.2.2 es la IP especial del emulador Android para referirse
  // a localhost de tu PC donde corre el servidor Node.js
  final String _baseUrl = 'http://10.0.2.2:3000';

  // Busca el historial clínico de un paciente por su ID
  // Llama al endpoint GET /historial/:pacienteId del servidor
  Future<HistorialClinico?> buscarPorPacienteId(String pacienteId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/historial/$pacienteId'),
    );
    // Si el servidor devuelve 404, el paciente no existe
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) throw Exception('Error: ${response.body}');
    // Decodifica el JSON y lo convierte en objeto HistorialClinico
    return HistorialClinico.fromJson(jsonDecode(response.body));
  }

  // Agrega una nueva consulta al historial del paciente
  // Usa $push en MongoDB para agregar al array sin borrar los anteriores
  // Llama al endpoint POST /historial/:pacienteId/consulta
  Future<void> agregarConsulta(String pacienteId, Consulta consulta) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/historial/$pacienteId/consulta'),
      headers: {'Content-Type': 'application/json'},
      // Convierte la consulta a JSON para enviarla en el cuerpo del POST
      body: jsonEncode(consulta.toJson()),
    );
    if (response.statusCode != 200) throw Exception('Error: ${response.body}');
  }

  // BONUS: Filtra historiales por rango de fechas
  // Usa $gte (mayor o igual) y $lte (menor o igual) de MongoDB
  // Llama al endpoint GET /historial?gte=fecha1&lte=fecha2
  Future<List<HistorialClinico>> filtrarPorFechas(
    String gte,
    String lte,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/historial?gte=$gte&lte=$lte'),
    );
    if (response.statusCode != 200) throw Exception('Error: ${response.body}');
    // Decodifica el array JSON y convierte cada elemento
    final List data = jsonDecode(response.body);
    return data.map((d) => HistorialClinico.fromJson(d)).toList();
  }
}
