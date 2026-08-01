import 'package:flutter/material.dart';
import 'package:calcforense/Interfaz/lamendin_screen.dart';
import 'package:calcforense/modelos/calculo_realizado.dart';
import 'package:calcforense/modelos/individuo.dart';

/// Pantalla de detalle de un caso registrado.
///
/// Concentra el acceso a métodos forenses, el historial de resultados y un
/// módulo de promedio interactivo por selección múltiple.
class DetalleCasoScreen extends StatefulWidget {
  final Individuo individuo;

  const DetalleCasoScreen({super.key, required this.individuo});

  @override
  State<DetalleCasoScreen> createState() => _DetalleCasoScreenState();
}

class _DetalleCasoScreenState extends State<DetalleCasoScreen> {
  // Conjunto de cálculos seleccionados por el usuario para promediar.
  // Se usa un Set para evitar duplicados y permitir búsqueda O(1).
  final Set<CalculoRealizado> _seleccionados = {};

  /// Construye la vista de detalle con tres secciones principales:
  ///   - Botón "Métodos": abre la pantalla del método Lamendin para este caso.
  ///   - Botón "Resultados": muestra un diálogo con el historial completo.
  ///   - Módulo de promedio: permite seleccionar cálculos y promediar sus edades.
  ///
  /// Al regresar de LamendinScreen, se refresca el estado para reflejar
  /// cualquier nuevo cálculo agregado al historial.
  @override
  Widget build(BuildContext context) {
    final individuo = widget.individuo;

    return Scaffold(
      appBar: AppBar(
        title: Text('Caso: ${individuo.id}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // --- Botón de métodos ---
          ElevatedButton.icon(
            onPressed: () {
              // Abre el método Lamendin para este caso (no Modo Libre).
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LamendinScreen(
                    individuo: widget.individuo,
                    modoLibre: false,
                  ),
                ),
              ).then((_) {
                // Al regresar de LamendinScreen, refrescamos la UI para reflejar
                // cualquier cambio en el historial (por referencia).
                if (mounted) setState(() {});
              });
            },
            icon: const Icon(Icons.calculate),
            label: const Text('Métodos'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 12),

          // --- Botón de resultados ---
          OutlinedButton.icon(
            onPressed: () => _mostrarResultados(context, individuo),
            icon: const Icon(Icons.assessment),
            label: const Text('Resultados'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 20),

          // --- Módulo de promedio (selección múltiple) ---
          const Text(
            'Promedio de Edad Estimada',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (individuo.historialCalculos.isEmpty)
            const Text(
              'No hay cálculos para promediar.',
              style: TextStyle(color: Colors.grey),
            )
          else
            Column(
              children: [
                // Checkboxes funcionales conectados al estado local.
                ...individuo.historialCalculos.map((c) {
                  final esLam = c.metodo == 'Lamendin';
                  final marcado = _seleccionados.contains(c);
                  return CheckboxListTile(
                    title: Text(c.metodo),
                    subtitle: Text(
                      esLam
                          ? 'Edad: ${c.resultado.edadEstimada.toStringAsFixed(2)} años'
                          : 'Fecha: ${_formatearFecha(c.fecha)}',
                    ),
                    value: marcado,
                    // Actualiza el conjunto de seleccionados y refresca la UI.
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _seleccionados.add(c);
                        } else {
                          _seleccionados.remove(c);
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _seleccionados.isEmpty
                      ? null
                      : () => _calcularPromedio(context),
                  icon: const Icon(Icons.functions),
                  label: const Text('Calcular Promedio de Seleccionados'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Muestra un diálogo modal con el historial de cálculos del caso.
  ///
  /// Recorre [individuo.historialCalculos] y genera una lista interactiva
  /// donde cada ítem muestra el método, la fecha y la edad estimada.
  /// Si no hay cálculos, informa al usuario con un [SnackBar].
  Future<void> _mostrarResultados(BuildContext context, Individuo individuo) async {
    final items = individuo.historialCalculos;
    if (items.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sin resultados aún.')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Resultados de ${individuo.id}'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final c = items[index];
                return ListTile(
                  title: Text(c.metodo),
                  subtitle: Text(_formatearFecha(c.fecha)),
                  trailing: Text(
                    '${c.resultado.edadEstimada.toStringAsFixed(2)} años',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  /// Calcula el promedio simple de las edades estimadas de los elementos
  /// marcados en [_seleccionados] y muestra el resultado en un diálogo.
  ///
  /// Utiliza `fold` para sumar todas las edades y divide entre la cantidad
  /// de elementos seleccionados. Solo se ejecuta si hay al menos un ítem
  /// marcado en el conjunto de seleccionados.
  Future<void> _calcularPromedio(BuildContext context) async {
    if (_seleccionados.isEmpty) return;

    final suma = _seleccionados.fold<double>(
      0.0,
      (acc, c) => acc + c.resultado.edadEstimada,
    );
    final promedio = suma / _seleccionados.length;

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Promedio de Edad Estimada'),
          content: Text(
            '${promedio.toStringAsFixed(2)} años',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  /// Formatea una fecha a dd/mm/aaaa para mostrar en la interfaz.
  ///
  /// Aplica relleno con ceros a día y mes para garantizar siempre dos dígitos.
  String _formatearFecha(DateTime f) {
    final dia = f.day.toString().padLeft(2, '0');
    final mes = f.month.toString().padLeft(2, '0');
    return '$dia/$mes/${f.year}';
  }
}
