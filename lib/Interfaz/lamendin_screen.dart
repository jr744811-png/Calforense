import 'package:flutter/material.dart';
import 'package:calcforense/logica/formula_lamendin.dart';
import 'package:calcforense/modelos/resultado_lamendin.dart';
import 'package:calcforense/modelos/calculo_realizado.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';

/// Pantalla de cálculo del Método Lamendin (1992).
///
/// Añade un campo opcional de estructura dental. Al calcular con éxito,
/// genera un [CalculoRealizado] y lo agrega al historial del [Individuo].
/// Si no está en Modo Libre, persiste el cambio en disco y cierra la pantalla.
class LamendinScreen extends StatefulWidget {
  /// Caso al que pertenece este cálculo.
  final Individuo individuo;

  /// Si es true, no se persiste en disco (cálculo temporal).
  final bool modoLibre;

  const LamendinScreen({
    super.key,
    required this.individuo,
    this.modoLibre = false,
  });

  @override
  State<LamendinScreen> createState() => _LamendinScreenState();
}

class _LamendinScreenState extends State<LamendinScreen> {
  final LogicaLamendin _logica = LogicaLamendin();

  final TextEditingController _raizCtrl = TextEditingController();
  final TextEditingController _transCtrl = TextEditingController();
  final TextEditingController _perioCtrl = TextEditingController();
  final TextEditingController _estructuraCtrl = TextEditingController();

  ResultadoLamendin? _resultado;
  String _error = "";

  /// Ejecuta el cálculo, guarda el resultado en el historial del individuo
  /// y, si aplica, lo persiste en disco antes de cerrar la pantalla.
  Future<void> _calcular() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _error = "";
      _resultado = null;
    });

    try {
      final res = _logica.calcular(
        textoRaiz: _raizCtrl.text,
        textoTranslucidez: _transCtrl.text,
        textoPeriodonto: _perioCtrl.text,
      );

      // Envolvemos el resultado en un objeto de historial con fecha y método.
      final calculo = CalculoRealizado(
        metodo: 'Lamendin',
        fecha: DateTime.now(),
        resultado: ResultadoLamendin(
          edadEstimada: res.edadEstimada,
          rangoMinimo: res.rangoMinimo,
          rangoMaximo: res.rangoMaximo,
          indiceP: res.indiceP,
          indiceT: res.indiceT,
          estructuraDental: _estructuraCtrl.text.trim().isEmpty
              ? null
              : _estructuraCtrl.text.trim(),
        ),
      );

      // Agregamos al historial del individuo (por referencia).
      widget.individuo.historialCalculos.add(calculo);

      // También registramos el resultado en el mapa [resultados]
      // indexado por nombre de método para acceso rápido.
      widget.individuo.resultados['Lamendin'] = calculo.resultado.toJson();

      // Si no es Modo Libre, persistimos en disco.
      if (!widget.modoLibre) {
        await AlmacenamientoServicio.actualizarCaso(widget.individuo);
      }

      setState(() => _resultado = calculo.resultado);

      // Regresamos a la pantalla anterior una vez guardado.
      // Usamos un post-frame callback para asegurar que la tarjeta de
      // resultados se renderice antes de cerrar la pantalla.
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: Verifique los datos. Debe ser un número mayor a 0.";
      });
    }
  }

  @override
  /// Libera todos los [TextEditingController] para evitar fugas de memoria.
  ///
  /// Se ejecuta automáticamente cuando el widget se elimina del árbol de
  /// navegación. Es fundamental llamar a `super.dispose()` al final.
  void dispose() {
    _raizCtrl.dispose();
    _transCtrl.dispose();
    _perioCtrl.dispose();
    _estructuraCtrl.dispose();
    super.dispose();
  }

  @override
  /// Renderiza el formulario de cálculo con los campos requeridos y el
  /// resultado visual (índices, edad estimada y estructura dental opcional).
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.modoLibre ? 'Modo Libre - Lamendin' : 'Caso: ${widget.individuo.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Estimacion de edad en adultos mediante translúcidez radicular y periodontosis. Útil para mayores de 25 años en dientes unirradiculares.",
              style: TextStyle(color: Colors.black, fontSize: 16),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _raizCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Altura Raíz (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _transCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Altura Translucidez (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _perioCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Altura Periodontosis (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const Text(
              "Retraccion de la encia",
              style: TextStyle(color: Colors.black, fontSize: 12),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 10),
            // --- Campo opcional de estructura dental ---
            TextField(
              controller: _estructuraCtrl,
              decoration: const InputDecoration(
                labelText: "Estructura Dental (Opcional)",
                border: OutlineInputBorder(),
                hintText: "ej: Incisivo Central Superior Izquierdo",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _calcular,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              icon: Icon(
                Icons.calculate,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                "CALCULAR EDAD",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
            if (_resultado != null) ...[
              const SizedBox(height: 20),
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      const Text(
                        "Índices Calculados (Porcentajes)",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Índice P: ${_resultado!.indiceP.toStringAsFixed(2)}%",
                          ),
                          Text(
                            "Índice T: ${_resultado!.indiceT.toStringAsFixed(2)}%",
                          ),
                        ],
                      ),
                      if (_resultado!.estructuraDental != null) ...[
                        const Divider(),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Estructura: ${_resultado!.estructuraDental}",
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Card(
                color: Colors.green.shade50,
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        "EDAD ESTIMADA",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${_resultado!.edadEstimada.toStringAsFixed(2)} años",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(),
                      const Text("Margen de Error: ±10 años"),
                      Text(
                        "Rango: ${_resultado!.rangoMinimo.toStringAsFixed(2)} - ${_resultado!.rangoMaximo.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
