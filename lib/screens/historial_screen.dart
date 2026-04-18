import 'package:flutter/material.dart';
import '../models/historial_clinico.dart';
import '../repositories/historial_repository.dart';
import 'nueva_consulta_screen.dart';

// Pantalla principal que muestra el historial clínico de un paciente
class HistorialScreen extends StatefulWidget {
  final HistorialRepository repo;
  const HistorialScreen({super.key, required this.repo});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _busquedaCtrl = TextEditingController(); // Campo de búsqueda por ID
  HistorialClinico? _historial; // Historial encontrado, null si no hay búsqueda
  bool _cargando = false; // Controla el indicador de carga
  String? _error; // Mensaje de error si algo falla

  // Busca el historial del paciente en el servidor
  void _buscar() async {
    if (_busquedaCtrl.text.isEmpty) return;
    // Resetea el estado antes de buscar
    setState(() {
      _cargando = true;
      _error = null;
      _historial = null;
    });
    try {
      // Llama al repositorio para buscar por ID de paciente
      final resultado = await widget.repo.buscarPorPacienteId(
        _busquedaCtrl.text.trim(),
      );
      setState(() {
        _historial = resultado;
        _cargando = false;
        // Si no encontró nada, muestra mensaje
        if (resultado == null) _error = 'No se encontró historial para ese ID';
      });
    } catch (e) {
      // Error de conexión u otro error
      setState(() {
        _error = 'Error de conexión: $e';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historial Clínico')),
      body: Column(
        children: [
          // Barra de búsqueda por ID de paciente
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _busquedaCtrl,
                    decoration: InputDecoration(
                      labelText: 'ID de paciente (ej: P001)',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _buscar(), // Busca al presionar Enter
                  ),
                ),
                IconButton(onPressed: _buscar, icon: Icon(Icons.search)),
              ],
            ),
          ),
          // Muestra loading mientras carga
          if (_cargando)
            Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          // Muestra error si existe
          if (_error != null)
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(_error!, style: TextStyle(color: Colors.red)),
            ),
          // Muestra el historial si se encontró
          if (_historial != null) ...[
            // Tarjeta con info del paciente
            Padding(
              padding: EdgeInsets.all(8),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.person, size: 40),
                  title: Text(
                    _historial!.nombre,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Text(
                    'ID: ${_historial!.pacienteId} — ${_historial!.consultas.length} consultas',
                  ),
                ),
              ),
            ),
            // Timeline de consultas usando ListView.builder
            Expanded(
              child: ListView.builder(
                itemCount: _historial!.consultas.length,
                itemBuilder: (_, i) {
                  final c = _historial!.consultas[i];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      // Número de consulta en orden
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(c.motivo),
                      subtitle: Text('${c.diagnostico} — ${c.medico}'),
                      // Fecha en la esquina derecha
                      trailing: Text(
                        c.fecha,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
      // Botón para agregar consulta, solo visible si hay un historial cargado
      floatingActionButton:
          _historial != null
              ? FloatingActionButton(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => NuevaConsultaScreen(
                              repo: widget.repo,
                              pacienteId: _historial!.pacienteId,
                            ),
                      ),
                    ).then((_) => _buscar()), // Al volver recarga el historial
                child: Icon(Icons.add),
              )
              : null,
    );
  }
}
