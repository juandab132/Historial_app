import 'package:flutter/material.dart';
import '../models/historial_clinico.dart';
import '../repositories/historial_repository.dart';

// Pantalla con formulario para agregar una nueva consulta médica
class NuevaConsultaScreen extends StatefulWidget {
  final HistorialRepository repo;
  final String pacienteId; // ID del paciente al que se le agrega la consulta
  const NuevaConsultaScreen({
    super.key,
    required this.repo,
    required this.pacienteId,
  });

  @override
  State<NuevaConsultaScreen> createState() => _NuevaConsultaScreenState();
}

class _NuevaConsultaScreenState extends State<NuevaConsultaScreen> {
  // Controladores para leer el texto de cada campo del formulario
  final _motivoCtrl = TextEditingController();
  final _diagnosticoCtrl = TextEditingController();
  final _medicoCtrl = TextEditingController();
  bool _guardando = false; // Controla si se muestra el loading

  // Función que se ejecuta al presionar "Guardar"
  void _guardar() async {
    // Validación: todos los campos deben estar llenos
    if (_motivoCtrl.text.isEmpty ||
        _diagnosticoCtrl.text.isEmpty ||
        _medicoCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Completa todos los campos')));
      return;
    }
    setState(() => _guardando = true); // Muestra loading
    try {
      // Crea el objeto Consulta con la fecha actual automáticamente
      final consulta = Consulta(
        fecha: DateTime.now().toIso8601String().substring(
          0,
          10,
        ), // Formato YYYY-MM-DD
        motivo: _motivoCtrl.text,
        diagnostico: _diagnosticoCtrl.text,
        medico: _medicoCtrl.text,
      );
      // Llama al repositorio para guardar en MongoDB via servidor Node.js
      await widget.repo.agregarConsulta(widget.pacienteId, consulta);
      if (mounted) {
        // SnackBar de éxito y regresa a la pantalla anterior
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Consulta agregada exitosamente')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      // SnackBar de error si algo falla
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _guardando = false); // Oculta loading
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nueva Consulta')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Campo para el motivo de la consulta
            TextField(
              controller: _motivoCtrl,
              decoration: InputDecoration(labelText: 'Motivo de consulta'),
            ),
            // Campo para el diagnóstico
            TextField(
              controller: _diagnosticoCtrl,
              decoration: InputDecoration(labelText: 'Diagnóstico'),
            ),
            // Campo para el nombre del médico
            TextField(
              controller: _medicoCtrl,
              decoration: InputDecoration(labelText: 'Médico'),
            ),
            SizedBox(height: 24),
            // Muestra loading mientras guarda, o el botón si no está guardando
            _guardando
                ? CircularProgressIndicator()
                : ElevatedButton(
                  onPressed: _guardar,
                  child: Text('Guardar Consulta'),
                ),
          ],
        ),
      ),
    );
  }
}
