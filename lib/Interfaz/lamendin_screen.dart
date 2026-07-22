import 'package:flutter/material.dart';
import 'package:calcforense/Interfaz/resultados_globales_screen.dart';
import 'package:calcforense/logica/formula_lamendin.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';

/// Pantalla de cálculo del Método Lamendin (1992).
///
/// Recibe el [Individuo] actual (activo y persistido, o temporal en Modo Libre).
/// Al calcular con éxito, asigna el [ResultadoLamendin] al objeto recibido
/// (Dart pasa objetos por referencia) y, si NO es Modo Libre, lo persiste en
/// disco antes de hacer [Navigator.pop].
class LamendinScreen extends StatefulWidget {
  /// Caso al que pertenecen los resultados de este cálculo.
  final Individuo individuo;

  /// true => el caso es temporal y volátil (no se persiste).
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

  ResultadoLamendin? _resultado;
  String _error = "";

  @override
  void initState() {
    super.initState();
    // Si el individuo ya tiene un resultado previo, precargamos los campos
    // para que el perito pueda revisar/editar los valores.
    final previo = widget.individuo.resultadoLamendin;
    if (previo != null) {
      _resultado = previo;
    }
  }

  /// Ejecuta el cálculo forense, guarda el resultado en el individuo y
  /// persiste en disco (si aplica) antes de regresar a la pantalla anterior.
  Future<void> _calcular() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _error = "";
      _resultado = null;
    });

    try {
      // Delegamos el cálculo puro a la capa de lógica.
      final res = _logica.calcular(
        textoRaiz: _raizCtrl.text,
        textoTranslucidez: _transCtrl.text,
        textoPeriodonto: _perioCtrl.text,
      );

      // PASO CLAVE: asignamos el resultado al objeto Individuo recibido
      // (por referencia). El menú e informe verán el caso como "procesado".
      widget.individuo.resultadoLamendin = res;

      // Si NO es Modo Libre, persistimos inmediatamente en el disco físico.
      if (!widget.modoLibre) {
        await AlmacenamientoServicio.actualizarCaso(widget.individuo);
      }

      // Regresamos a la pantalla anterior ya con el dato guardado.
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _error = "Error: Verifique los datos. Debe ser un número mayor a 0.";
      });
    }
  }

  /// Libera los controladores al destruir el widget.
  @override
  void dispose() {
    _raizCtrl.dispose();
    _transCtrl.dispose();
    _perioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Caso: ${widget.individuo.id}",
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: "Altura Raíz (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _transCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: "Altura Translucidez (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _perioCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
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
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _calcular,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 20,
                ),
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
            const SizedBox(height: 10),
            // Acceso rápido al informe global desde esta misma pantalla.
            if (widget.individuo.tieneResultados)
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ResultadosGlobalesScreen(individuo: widget.individuo),
                    ),
                  );
                },
                icon: const Icon(Icons.assessment),
                label: const Text('Ver Informe Global'),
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
