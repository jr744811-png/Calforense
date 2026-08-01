import 'package:calcforense/modelos/resultado_lamendin.dart';

/// Lógica de cálculo del Método Lamendin (1992).
///
/// Este método estima la edad en individuos adultos a partir de dos mediciones
/// radiológicas sobre dientes unirradiculares:
///   1. Translucidez radicular (altura de la raíz que presenta opacidad).
///   2. Altura del periodonto (retracción de la encía).
///
/// Fórmula resumida:
///   - Índice P = (translucidez / altura_raíz) * 100
///   - Índice T = (periodontosis / altura_raíz) * 100
///   - Edad = 0,38 * P + 0,78 * T + 21,07
///
/// Valida que todas las entradas sean numéricas y mayores a cero antes de
/// realizar el cálculo.
class LogicaLamendin {
  /// Calcula la edad estimada, los índices P y T, y el rango de error.
  ///
  /// Parámetros:
  /// - [textoRaiz]: Altura total de la raíz en milímetros (mm).
  /// - [textoTranslucidez]: Altura de la zona translúcida en mm.
  /// - [textoPeriodonto]: Altura de la retracción gingival/periodontosis en mm.
  ///
  /// Retorna un [ResultadoLamendin] con todos los valores calculados.
  ///
  /// Lanza [FormatException] si algún valor no es numérico o [RangeError]
  /// si algún valor es menor o igual a cero.
  ResultadoLamendin calcular({
    required String textoRaiz,
    required String textoTranslucidez,
    required String textoPeriodonto,
  }) {
    // Parseamos las entradas de texto a double. Si el formato es inválido,
    // double.parse lanza FormatException, lo cual se captura en la UI.
    final raiz = double.parse(textoRaiz);
    final trans = double.parse(textoTranslucidez);
    final perio = double.parse(textoPeriodonto);

    // Validación de rangos: todas las medidas deben ser mayores a cero.
    // Una raíz o translucidez de cero o negativo no tiene sentido físico.
    if (raiz <= 0 || trans <= 0 || perio <= 0) {
      throw RangeError('Todas las medidas deben ser mayores a 0.');
    }

    // Cálculo de los índices porcentuales.
    final indiceP = (trans / raiz) * 100;
    final indiceT = (perio / raiz) * 100;

    // Aplicación de la fórmula de regresión de Lamendin (1992).
    final edadEstimada = (0.38 * indiceP) + (0.78 * indiceT) + 21.07;

    // El margen de error reportado en la bibliografía es aproximadamente ±10 años.
    final rangoMinimo = edadEstimada - 10;
    final rangoMaximo = edadEstimada + 10;

    return ResultadoLamendin(
      edadEstimada: edadEstimada,
      rangoMinimo: rangoMinimo < 0 ? 0 : rangoMinimo,
      rangoMaximo: rangoMaximo,
      indiceP: indiceP,
      indiceT: indiceT,
    );
  }
}
