// Modelo que representa una consulta médica individual
class Consulta {
  final String fecha;
  final String motivo;
  final String diagnostico;
  final String medico;

  Consulta({
    required this.fecha,
    required this.motivo,
    required this.diagnostico,
    required this.medico,
  });

  // Convierte un JSON (respuesta del servidor) en un objeto Consulta
  factory Consulta.fromJson(Map<String, dynamic> json) {
    return Consulta(
      fecha: json['fecha'] ?? '',
      motivo: json['motivo'] ?? '',
      diagnostico: json['diagnostico'] ?? '',
      medico: json['medico'] ?? '',
    );
  }

  // Convierte el objeto Consulta en JSON para enviarlo al servidor
  Map<String, dynamic> toJson() => {
    'fecha': fecha,
    'motivo': motivo,
    'diagnostico': diagnostico,
    'medico': medico,
  };
}

// Modelo que representa el historial completo de un paciente
// Contiene una lista de consultas embebidas (documentos embebidos de MongoDB)
class HistorialClinico {
  final String? id; // ID generado por MongoDB (_id)
  final String pacienteId; // ID del paciente para buscar su historial
  final String nombre; // Nombre del paciente
  final List<Consulta> consultas; // Lista de todas sus consultas

  HistorialClinico({
    this.id,
    required this.pacienteId,
    required this.nombre,
    required this.consultas,
  });

  // Convierte el JSON de MongoDB en un objeto HistorialClinico
  // MongoDB devuelve _id como objeto, por eso usamos toString()
  factory HistorialClinico.fromJson(Map<String, dynamic> json) {
    return HistorialClinico(
      id: json['_id']?.toString(),
      pacienteId: json['paciente_id'] ?? '',
      nombre: json['nombre'] ?? '',
      // Convierte cada elemento del array 'consultas' en un objeto Consulta
      consultas:
          (json['consultas'] as List<dynamic>? ?? [])
              .map((c) => Consulta.fromJson(c))
              .toList(),
    );
  }

  // Convierte el objeto a JSON para enviarlo al servidor
  Map<String, dynamic> toJson() => {
    'paciente_id': pacienteId,
    'nombre': nombre,
    'consultas': consultas.map((c) => c.toJson()).toList(),
  };
}
