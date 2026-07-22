import 'package:flutter/material.dart';
import 'package:calcforense/Interfaz/home_screen.dart';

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
      home: HomeScreen(),
    );
  }
}
