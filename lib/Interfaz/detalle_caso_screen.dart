import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calcforense/modelos/calculo_realizado.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';
import 'package:calcforense/Interfaz/seleccion_metodo_screen.dart';

/// Pantalla de detalle de un caso registrado.
/// Concentra el acceso a métodos forenses, el historial de resultados,
/// módulo de promedio interactivo y opciones de copia/eliminación por cálculo.
class DetalleCasoScreen extends StatefulWidget {
  final Individuo individuo;

  const DetalleCasoScreen({super.key, required this.individuo});

  @override
  State<DetalleCasoScreen> createState() => _DetalleCasoScreenState();
}

class _DetalleCasoScreenState extends State<DetalleCasoScreen> {
  // Conjunto de cálculos seleccionados por el usuario para promediar
  final Set<CalculoRealizado> _seleccionados = {};

  /// Copia un informe estructurado del resultado al portapapeles del dispositivo.
  Future<void> _copiarAlPortapapeles(
      BuildContext context, CalculoRealizado c) async {
    final res = c.resultado;
    final estructuraText = (res.estructuraDental != null &&
            res.estructuraDental!.trim().isNotEmpty)
        ? '\n- Estructura dental: ${res.estructuraDental}'
        : '';

    final textoReporte = '''
=== RESULTADO ${c.metodo.toUpperCase()} ===
Caso: ${widget.individuo.id}
Edad Estimada: ${res.edadEstimada.toStringAsFixed(2)} años (Rango: ${res.rangoMinimo.toStringAsFixed(2)} - ${res.rangoMaximo.toStringAsFixed(2)})
- Largo de la raíz: ${res.largoRaiz.toStringAsFixed(2)} mm
- Periodontosis: ${res.periodontosis.toStringAsFixed(2)} mm
- Transparencia radicular: ${res.transparenciaRadicular.toStringAsFixed(2)} mm$estructuraText
- Fecha de registro: ${_formatearFecha(c.fecha)}
''';

    await Clipboard.setData(ClipboardData(text: textoReporte));

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Información copiada al portapapeles.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Confirma y elimina un cálculo del historial en memoria RAM y disco.
  Future<void> _eliminarCalculo(
      BuildContext dialogContext, CalculoRealizado calculo) async {
    final confirmado = await showDialog<bool>(
      context: dialogContext,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cálculo'),
        content: const Text(
          '¿Está seguro de que desea eliminar este resultado del historial?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    // Removemos del historial y de los seleccionados
    setState(() {
      widget.individuo.historialCalculos.remove(calculo);
      _seleccionados.remove(calculo);
    });

    // Cierra el cuadro modal
    if (dialogContext.mounted) {
      Navigator.pop(dialogContext);
    }

    // Actualizamos disco
    try {
      await AlmacenamientoServicio.actualizarCaso(widget.individuo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resultado eliminado del historial.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar el disco.')),
        );
      }
    }
  }

  /// Muestra un cuadro de diálogo emergente con los parámetros completos
  /// y los botones de acción para Copiar, Eliminar y Cerrar.
  void _mostrarDetalleCalculo(BuildContext context, CalculoRealizado c) {
    final res = c.resultado;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Detalle: ${c.metodo}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    '${res.edadEstimada.toStringAsFixed(2)} años',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Rango: ${res.rangoMinimo.toStringAsFixed(2)} - ${res.rangoMaximo.toStringAsFixed(2)} años',
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
                const Divider(height: 20),
                _construirFilaInfo(
                  'Largo de la raíz:',
                  '${res.largoRaiz.toStringAsFixed(2)} mm',
                ),
                _construirFilaInfo(
                  'Periodontosis:',
                  '${res.periodontosis.toStringAsFixed(2)} mm',
                ),
                _construirFilaInfo(
                  'Transparencia radicular:',
                  '${res.transparenciaRadicular.toStringAsFixed(2)} mm',
                ),
                if (res.estructuraDental != null &&
                    res.estructuraDental!.isNotEmpty)
                  _construirFilaInfo(
                    'Estructura dental:',
                    res.estructuraDental!,
                  ),
                _construirFilaInfo(
                  'Fecha de registro:',
                  _formatearFecha(c.fecha),
                ),
                const Divider(height: 20),
                const Text(
                  'Referencia:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  '', // Espacio reservado para información bibliográfica
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          actions: [
            // Botón 1: Copiar resultados al portapapeles
            TextButton.icon(
              onPressed: () => _copiarAlPortapapeles(dialogContext, c),
              icon: const Icon(Icons.copy_outlined, size: 18),
              label: const Text('Copiar'),
            ),
            // Botón 2: Eliminar este resultado
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => _eliminarCalculo(dialogContext, c),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Eliminar'),
            ),
            // Botón 3: Cerrar modal
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  /// Helper para construir filas de texto formateadas
  Widget _construirFilaInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(color: Colors.black54)),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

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
          // --- Botón de acceso a Métodos ---
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      SeleccionMetodoScreen(individuo: widget.individuo),
                ),
              );

              if (mounted) {
                setState(() {});
              }
            },
            icon: const Icon(Icons.calculate),
            label: const Text('Métodos'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 20),

          // --- Módulo de Promedio y Lista de Resultados ---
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
                    secondary: IconButton(
                      icon:
                          const Icon(Icons.info_outline, color: Colors.indigo),
                      tooltip: 'Ver detalle completo',
                      onPressed: () => _mostrarDetalleCalculo(context, c),
                    ),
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

  /// Promedio simple de edades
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

  /// Formato de fecha
  String _formatearFecha(DateTime f) {
    final dia = f.day.toString().padLeft(2, '0');
    final mes = f.month.toString().padLeft(2, '0');
    return '$dia/$mes/${f.year}';
  }
}
