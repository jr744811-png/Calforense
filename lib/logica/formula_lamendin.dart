class ResultadoLamendin {
  final double edadEstimada;
  final double rangoMinimo;
  final double rangoMaximo;
  final double indiceP;
  final double indiceT;

  ResultadoLamendin({
    required this.edadEstimada,
    required this.rangoMinimo,
    required this.rangoMaximo,
    required this.indiceP,
    required this.indiceT,
  });

  // ----- Serialización JSON (no altera la lógica de cálculo) -----

  /// Convierte el resultado a un mapa JSON persistible.
  Map<String, dynamic> toJson() => {
        'edadEstimada': edadEstimada,
        'rangoMinimo': rangoMinimo,
        'rangoMaximo': rangoMaximo,
        'indiceP': indiceP,
        'indiceT': indiceT,
      };

  /// Reconstruye un resultado desde un mapa JSON del disco.
  factory ResultadoLamendin.fromJson(Map<String, dynamic> json) => ResultadoLamendin(
        edadEstimada: (json['edadEstimada'] as num).toDouble(),
        rangoMinimo: (json['rangoMinimo'] as num).toDouble(),
        rangoMaximo: (json['rangoMaximo'] as num).toDouble(),
        indiceP: (json['indiceP'] as num).toDouble(),
        indiceT: (json['indiceT'] as num).toDouble(),
      );
}

class LogicaLamendin {
  ResultadoLamendin calcular({
    required String textoRaiz,
    required String textoPeriodonto,
    required String textoTranslucidez,
  }) {
    final alturaRaiz = _limpiarNumero(textoRaiz);
    final alturaPeriodonto = _limpiarNumero(textoPeriodonto);
    final alturaTranslucidez = _limpiarNumero(textoTranslucidez);

    if (alturaRaiz <= 0) {
      throw Exception('La altura de la raíz debe ser mayor a 0.');
    }

    final indiceP = (alturaPeriodonto / alturaRaiz) * 100;
    final indiceT = (alturaTranslucidez / alturaRaiz) * 100;
    final edad = (0.18 * indiceP) + (0.42 * indiceT) + 25.53;

    return ResultadoLamendin(
      edadEstimada: edad,
      rangoMinimo: edad - 10.0,
      rangoMaximo: edad + 10.0,
      indiceP: indiceP,
      indiceT: indiceT,
    );
  }

  double _limpiarNumero(String texto) {
    if (texto.isEmpty) return 0.0;

    try {
      final normalizado = texto.replaceAll(',', '.').trim();
      return double.parse(normalizado);
    } on FormatException {
      throw Exception('Ingrese valores numéricos válidos.');
    }
  }
}
