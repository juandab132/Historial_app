import 'package:flutter/material.dart';
import 'repositories/historial_repository.dart';
import 'screens/historial_screen.dart';

// Punto de entrada de la aplicación
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Instancia del repositorio que se comparte en toda la app
  final repo = HistorialRepository();

  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Historial Clínico',
      debugShowCheckedModeBanner: false, // Oculta el banner de debug
      theme: ThemeData(primarySwatch: Colors.teal),
      home: HistorialScreen(repo: repo), // Pantalla inicial
    );
  }
}
