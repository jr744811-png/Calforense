/// Modelo de dominio que representa el resultado del cálculo forense
/// según el Método Lamendin (1992).
///
/// Este método estima la edad en adultos a partir de la translucidez radicular
/// y la altura del periodonto. Es aplicable en dientes unirradiculares de
/// individuos mayores de 25 años.
///
/// Estructura:
/// - [edadEstimada]: Edad calculada en años.
/// - [rangoMinimo] / [rangoMaximo]: Margen de error típico (±10 años).
/// - [indiceP]: Porcentaje de translucidez radicular (P).
/// - [indiceT]: Porcentaje de altura de periodonto (T).
/// - [estructuraDental]: Campo opcional que identifica el diente analizado.
class ResultadoLamendin {
  /// Edad estimada del individuo en años, calculada a partir de las mediciones.
  final double edadEstimada;

  /// Límite inferior del rango de confianza (edadEstimada - 10 años aprox.).
  final double rangoMinimo;

  /// Límite superior del rango de confianza (edadEstimada + 10 años aprox.).
  final double rangoMaximo;

  /// Índice de translucidez radicular expresado como porcentaje.
  final double indiceP;

  /// Índice de altura de periodonto expresado como porcentaje.
  final double indiceT;

  /// Identificación opcional de la pieza dental evaluada.
  /// Ejemplo: "Incisivo Central Superior Izquierdo".
  /// Si es null, no se registró estructura dental en el cálculo.
  final String? estructuraDental;

  /// Constructor principal del modelo ResultadoLamendin.
  ///
  /// Todos los campos numéricos son requeridos para el cálculo.
  /// [estructuraDental] es opcional y puede ser null.
  ResultadoLamendin({
    required this.edadEstimada,
    required this.rangoMinimo,
    required this.rangoMaximo,
    required this.indiceP,
    required this.indiceT,
    this.estructuraDental,
  });

  // ----- Serialización JSON (persistencia local) -----

  /// Convierte esta instancia a un mapa JSON serializable.
  ///
  /// Se utiliza para guardar el historial de cálculos en disco mediante
  /// archivos JSON locales. Los campos nullable se incluyen tal cual
  /// (null o valor).
  Map<String, dynamic> toJson() => {
        'edadEstimada': edadEstimada,
        'rangoMinimo': rangoMinimo,
        'rangoMaximo': rangoMaximo,
        'indiceP': indiceP,
        'indiceT': indiceT,
        'estructuraDental': estructuraDental,
      };

  /// Reconstruye un [ResultadoLamendin] desde un mapa JSON previamente serializado.
  ///
  /// Se emplea al cargar los casos guardados desde el almacenamiento local.
  /// Los valores numéricos se convierten explícitamente a [double] para
  /// evitar pérdida de precisión.
  factory ResultadoLamendin.fromJson(Map<String, dynamic> json) {
    return ResultadoLamendin(
      edadEstimada: (json['edadEstimada'] as num).toDouble(),
      rangoMinimo: (json['rangoMinimo'] as num).toDouble(),
      rangoMaximo: (json['rangoMaximo'] as num).toDouble(),
      indiceP: (json['indiceP'] as num).toDouble(),
      indiceT: (json['indiceT'] as num).toDouble(),
      estructuraDental: json['estructuraDental'] as String?,
    );
  }
}
