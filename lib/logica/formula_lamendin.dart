import 'package:calcforense/modelos/resultado_lamendin.dart';

/// Lógica de cálculo del Método Lamendin (1992).
///
/// Modulo desacoplado que procesa las fórmulas matemáticas puras
/// de estimación de edad en adultos mediante mediciones radiculares.
class LogicaLamendin {
  /// Realiza la evaluación matemática e instancia el [ResultadoLamendin]
  /// pasando de manera explícita todos los parámetros requeridos.
  ResultadoLamendin calcular({
    required String textoRaiz,
    required String textoTranslucidez,
    required String textoPeriodonto,
  }) {
    // 1. Conversión de entradas numéricas de texto a double
    final raiz = double.parse(textoRaiz);
    final trans = double.parse(textoTranslucidez);
    final perio = double.parse(textoPeriodonto);

    // 2. Validación de rangos: todas las medidas deben ser positivas
    if (raiz <= 0 || trans <= 0 || perio <= 0) {
      throw RangeError('Todas las medidas deben ser mayores a 0.');
    }

    // 3. Cálculo de los índices porcentuales P (periodontosis) y T (transparencia)
    final indiceP = (perio * 100) / raiz;
    final indiceT = (trans * 100) / raiz;

    // 4. Aplicación de la fórmula de regresión lineal de Lamendin
    final edadEstimada = (0.18 * indiceP) + (0.42 * indiceT) + 25.53;

    // 5. Cálculo del rango de error estándar (± 10 años)
    final rangoMinimo = edadEstimada - 10;
    final rangoMaximo = edadEstimada + 10;

    // 6. Instanciación del modelo asignando los argumentos nombrados requeridos
    return ResultadoLamendin(
      edadEstimada: edadEstimada,
      rangoMinimo: rangoMinimo < 0 ? 0 : rangoMinimo,
      rangoMaximo: rangoMaximo,
      indiceP: indiceP,
      indiceT: indiceT,
      largoRaiz: raiz,
      periodontosis: perio,
      transparenciaRadicular: trans,
    );
  }
}
