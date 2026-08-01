import 'dart:async';
import 'package:flutter/material.dart';
import 'package:calcforense/Interfaz/calc_forense_app.dart';

/// Punto de entrada principal tutorizado con captura global de excepciones.
///
/// Implementamos [runZonedGuarded] para crear un entorno aislado.
/// Esto atrapa cualquier error asíncrono (como fallos al escribir en disco)
/// y evita que la aplicación sufra un cierre inesperado (crash nativo).
void main() {
  // 1. Garantiza que la comunicación con el motor nativo de Flutter esté inicializada
  // antes de ejecutar cualquier código o construir la interfaz.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Captura los errores síncronos generados por el framework de Flutter (UI).
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('=== ERROR DE FLUTTER ===');
    debugPrint(details.exceptionAsString());
  };

  // 3. Ejecuta la aplicación dentro de una zona segura para errores asíncronos.
  runZonedGuarded(() {
    runApp(const CalcForenseApp());
  }, (Object error, StackTrace stackTrace) {
    // Si la escritura en disco falla fatalmente, se imprimirá aquí en lugar de cerrar la app.
    debugPrint('=== ERROR FATAL ATRAPADO EN SEGUNDO PLANO ===');
    debugPrint(error.toString());
    debugPrint(stackTrace.toString());
  });
}
