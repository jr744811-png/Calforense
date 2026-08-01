import 'package:flutter/material.dart';
import 'package:calcforense/Interfaz/home_screen.dart';

/// Widget raíz de la aplicación CalcForense.
/// Configura el tema global y define [HomeScreen] como la vista inicial.
class CalcForenseApp extends StatelessWidget {
  const CalcForenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalcForense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 35, 60, 201),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.teal.shade50,
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      // Instancia del Widget principal de la aplicación
      home: const HomeScreen(),
    );
  }
}
