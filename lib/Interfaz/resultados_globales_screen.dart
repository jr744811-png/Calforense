import 'package:flutter/material.dart';
import 'package:calcforense/modelos/individuo.dart';

/// Pantalla de informe (reporte global) de un caso.
///
/// Muestra el identificador, fecha de creación y el historial de cálculos
/// realizados sobre el [Individuo], incluyendo la estructura dental
/// opcional del Método Lamendin.
class ResultadosGlobalesScreen extends StatelessWidget {
  final Individuo individuo;

  const ResultadosGlobalesScreen({super.key, required this.individuo});

  /// Formatea una fecha a dd/mm/aaaa para presentarla en tarjetas y listas.
  String _formatearFecha(DateTime f) {
    final dia = f.day.toString().padLeft(2, '0');
    final mes = f.month.toString().padLeft(2, '0');
    return '$dia/$mes/${f.year}';
  }

  @override
  /// Renderiza el informe inmutable del caso: ID, fecha, historial de cálculos
  /// y detalle de resultados por método.
  Widget build(BuildContext context) {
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
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (individuo.historialCalculos.isEmpty)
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
              )
            else
              ...individuo.historialCalculos.map((c) {
                final esLam = c.metodo == 'Lamendin';
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.metodo,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text('Fecha: ${_formatearFecha(c.fecha)}'),
                        const Divider(),
                        if (esLam) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Índice P: ${c.resultado.indiceP.toStringAsFixed(2)}%'),
                              Text('Índice T: ${c.resultado.indiceT.toStringAsFixed(2)}%'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'EDAD ESTIMADA',
                            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                          Text(
                            '${c.resultado.edadEstimada.toStringAsFixed(2)} años',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            'Rango: ${c.resultado.rangoMinimo.toStringAsFixed(2)} - ${c.resultado.rangoMaximo.toStringAsFixed(2)}',
                          ),
                          if (c.resultado.estructuraDental != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              'Estructura: ${c.resultado.estructuraDental}',
                              style: const TextStyle(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
