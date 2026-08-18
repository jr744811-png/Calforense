/// Modelo de dominio que almacena los resultados del Método Lamendin
/// junto con las mediciones anatómicas de entrada.
class ResultadoLamendin {
  final double edadEstimada;
  final double rangoMinimo;
  final double rangoMaximo;
  final double indiceP;
  final double indiceT;
  final String? estructuraDental;

  // Mediciones de entrada requeridas (en milímetros)
  final double largoRaiz;
  final double periodontosis;
  final double transparenciaRadicular;

  /// Constructor principal con soporte para mediciones de entrada.
  ResultadoLamendin({
    required this.edadEstimada,
    required this.rangoMinimo,
    required this.rangoMaximo,
    required this.indiceP,
    required this.indiceT,
    this.estructuraDental,
    required this.largoRaiz,
    required this.periodontosis,
    required this.transparenciaRadicular,
  });

  // Mapeo JSON para persistencia en disco
  Map<String, dynamic> toJson() => {
        'edadEstimada': edadEstimada,
        'rangoMinimo': rangoMinimo,
        'rangoMaximo': rangoMaximo,
        'indiceP': indiceP,
        'indiceT': indiceT,
        'estructuraDental': estructuraDental,
        'largoRaiz': largoRaiz,
        'periodontosis': periodontosis,
        'transparenciaRadicular': transparenciaRadicular,
      };

  factory ResultadoLamendin.fromJson(Map<String, dynamic> json) {
    return ResultadoLamendin(
      edadEstimada: (json['edadEstimada'] as num).toDouble(),
      rangoMinimo: (json['rangoMinimo'] as num).toDouble(),
      rangoMaximo: (json['rangoMaximo'] as num).toDouble(),
      indiceP: (json['indiceP'] as num).toDouble(),
      indiceT: (json['indiceT'] as num).toDouble(),
      estructuraDental: json['estructuraDental'] as String?,
      largoRaiz: (json['largoRaiz'] as num? ?? 0.0).toDouble(),
      periodontosis: (json['periodontosis'] as num? ?? 0.0).toDouble(),
      transparenciaRadicular:
          (json['transparenciaRadicular'] as num? ?? 0.0).toDouble(),
    );
  }
}
