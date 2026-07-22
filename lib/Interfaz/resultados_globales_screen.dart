import 'package:flutter/material.dart';
import 'package:calcforense/modelos/individuo.dart';

/// Pantalla de informe (reporte global) de un caso.
///
/// Recibe el [Individuo] y expone de forma elegante su identidad y los
/// resultados forenses guardados en memoria. Si no hay métodos aplicados,
/// muestra un mensaje informativo en lugar de las tarjetas.
class ResultadosGlobalesScreen extends StatelessWidget {
  /// Caso del cual se construye el informe.
  final Individuo individuo;

  const ResultadosGlobalesScreen({super.key, required this.individuo});

  /// Formatea una [DateTime] a texto legible (dd/mm/aaaa hh:mm).
  /// Se hace manualmente para no depender del paquete intl.
  String _formatearFecha(DateTime f) {
    final dia = f.day.toString().padLeft(2, '0');
    final mes = f.month.toString().padLeft(2, '0');
    final hora = f.hour.toString().padLeft(2, '0');
    final minuto = f.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${f.year}  $hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    // Referencia corta al resultado guardado (puede ser null).
    final r = individuo.resultadoLamendin;

    return Scaffold(
      appBar: AppBar(
        title: Text('Informe: ${individuo.id}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- Cabecera: identidad del caso ---
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    const Text(
                      'Identificador del Caso',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    Text(
                      individuo.id,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    const Text(
                      'Fecha de Creación',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    Text(
                      _formatearFecha(individuo.fechaCreacion),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // --- Cuerpo condicional: resultados o mensaje vacío ---
            if (r != null) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Método Lamendin (1992)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: Colors.green.shade50,
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Índices P y T calculados.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Índice P: ${r.indiceP.toStringAsFixed(2)}%',
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            'Índice T: ${r.indiceT.toStringAsFixed(2)}%',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const Divider(height: 25),
                      // Edad estimada destacada.
                      const Text(
                        'EDAD ESTIMADA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${r.edadEstimada.toStringAsFixed(2)} años',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(),
                      const Text('Margen de Error: ±10 años'),
                      Text(
                        'Rango: ${r.rangoMinimo.toStringAsFixed(2)} - ${r.rangoMaximo.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else
              // Mensaje cuando aún no se aplicó ningún método.
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, size: 60, color: Colors.grey),
                    SizedBox(height: 15),
                    Text(
                      'No se han aplicado métodos forenses a este caso.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
