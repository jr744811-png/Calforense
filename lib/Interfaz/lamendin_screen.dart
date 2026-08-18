import 'package:flutter/material.dart';
import 'package:calcforense/logica/formula_lamendin.dart';
import 'package:calcforense/modelos/resultado_lamendin.dart';
import 'package:calcforense/modelos/calculo_realizado.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';

/// Pantalla de captura de datos para el Método Lamendin (1992).
class LamendinScreen extends StatefulWidget {
  final Individuo individuo;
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

  String _error = "";

  @override
  void dispose() {
    _raizCtrl.dispose();
    _transCtrl.dispose();
    _perioCtrl.dispose();
    _estructuraCtrl.dispose();
    super.dispose();
  }

  /// Muestra el cuadro de diálogo con la información bibliográfica e imágenes.
  void _mostrarInformacionBibliografica(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.menu_book, color: Colors.indigo),
              SizedBox(width: 8),
              Text('Información Bibliográfica'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Método Lamendin (1992)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                // --- ESPACIO EN BLANCO PARA TEXTO BIBLIOGRÁFICO ---
                const Text(
                  '', // <-- Colocar la información/texto bibliográfico aquí más adelante
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 15),

                // --- ÁREA RESERVADA PARA IMÁGENES ---
                const Text(
                  'Imágenes de referencia:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.image, size: 40, color: Colors.grey),
                        SizedBox(height: 4),
                        Text(
                          'Espacio reservado para imágenes\n(ej: Image.asset o Image.network)',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  /// Procesa los datos, muestra el diálogo de resultados y regresa.
  Future<void> _calcular() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = "");

    try {
      final raizVal = double.tryParse(_raizCtrl.text) ?? 0.0;
      final transVal = double.tryParse(_transCtrl.text) ?? 0.0;
      final perioVal = double.tryParse(_perioCtrl.text) ?? 0.0;

      final res = _logica.calcular(
        textoRaiz: _raizCtrl.text,
        textoTranslucidez: _transCtrl.text,
        textoPeriodonto: _perioCtrl.text,
      );

      final calculo = CalculoRealizado(
        metodo: 'Lamendin',
        fecha: DateTime.now(),
        resultado: ResultadoLamendin(
          edadEstimada: res.edadEstimada,
          rangoMinimo: res.rangoMinimo,
          rangoMaximo: res.rangoMaximo,
          indiceP: res.indiceP,
          indiceT: res.indiceT,
          largoRaiz: raizVal,
          periodontosis: perioVal,
          transparenciaRadicular: transVal,
          estructuraDental: _estructuraCtrl.text.trim().isEmpty
              ? null
              : _estructuraCtrl.text.trim(),
        ),
      );

      widget.individuo.historialCalculos.add(calculo);
      widget.individuo.resultados['Lamendin'] = calculo.resultado.toJson();

      if (!widget.modoLibre) {
        await AlmacenamientoServicio.actualizarCaso(widget.individuo);
      }

      if (!mounted) return;

      // Diálogo modal de resultados
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Resultado Lamendin'),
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
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      'Rango: ${res.rangoMinimo.toStringAsFixed(2)} - ${res.rangoMaximo.toStringAsFixed(2)} años',
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                  const Divider(height: 20),
                  _construirFilaInfo(
                    'Largo de la raíz:',
                    '${raizVal.toStringAsFixed(2)} mm',
                  ),
                  _construirFilaInfo(
                    'Periodontosis:',
                    '${perioVal.toStringAsFixed(2)} mm',
                  ),
                  _construirFilaInfo(
                    'Transparencia radicular:',
                    '${transVal.toStringAsFixed(2)} mm',
                  ),
                  if (calculo.resultado.estructuraDental != null)
                    _construirFilaInfo(
                      'Estructura dental:',
                      calculo.resultado.estructuraDental!,
                    ),
                  const Divider(height: 20),
                  const Text(
                    'Referencia:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '', // Dejada vacía según requerimiento
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Aceptar'),
              ),
            ],
          );
        },
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _error =
            "Error: Verifique las mediciones. Deben ser números mayores a 0.";
      });
    }
  }

  Widget _construirFilaInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.modoLibre
              ? 'Modo Libre - Lamendin'
              : 'Caso: ${widget.individuo.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          // Botón en la barra superior para desplegar la información bibliográfica
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Información Bibliográfica',
            onPressed: () => _mostrarInformacionBibliografica(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Estimación de edad en adultos mediante translucidez radicular y periodontosis (mayores de 25 años).",
              style: TextStyle(color: Colors.black87, fontSize: 15),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _raizCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Altura Raíz (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _transCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Transparencia radicular (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _perioCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Periodontosis (mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _estructuraCtrl,
              decoration: const InputDecoration(
                labelText: "Estructura Dental (Opcional)",
                border: OutlineInputBorder(),
                hintText: "ej: Incisivo Central Superior Izquierdo",
              ),
            ),
            const SizedBox(height: 20),

            // Botón secundario visible en la pantalla para abrir la información
            OutlinedButton.icon(
              onPressed: () => _mostrarInformacionBibliografica(context),
              icon: const Icon(Icons.menu_book),
              label: const Text('Ver Información Bibliográfica'),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _calcular,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              icon: const Icon(Icons.calculate),
              label: const Text(
                "CALCULAR EDAD",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                _error,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
