/// Modelo base para resultados de cálculo forense.
class ResultadoCalculo {
  final double edadEstimada;
  final double rangoMin;
  final double rangoMax;
  final String explicacion;

  ResultadoCalculo({
    required this.edadEstimada,
    required this.rangoMin,
    required this.rangoMax,
    required this.explicacion,
  });
}

class LogicaSucheyBrooks {
  static const Map<int, ({double min, double max, String descripcion})> _fases =
      {
        1: (
          min: 17,
          max: 19,
          descripcion: 'Superficie rugosa con crestas y surcos',
        ),
        2: (
          min: 20,
          max: 21,
          descripcion: 'Superficie aún rugosa, inicio de osificación',
        ),
        3: (min: 22, max: 24, descripcion: 'Osificación del borde ventral'),
        4: (
          min: 25,
          max: 29,
          descripcion: 'Formación de la superficie ventral',
        ),
        5: (min: 30, max: 34, descripcion: 'Superficie ventral casi completa'),
        6: (
          min: 35,
          max: 50,
          descripcion: 'Superficie ventral completa con margen definido',
        ),
      };

  ResultadoCalculo calcular({required int fase}) {
    final datos = _fases[fase];
    if (datos == null) {
      throw Exception('La fase debe estar entre 1 y 6.');
    }

    final edadMedia = (datos.min + datos.max) / 2;

    return ResultadoCalculo(
      edadEstimada: edadMedia,
      rangoMin: datos.min,
      rangoMax: datos.max,
      explicacion: 'Fase $fase: ${datos.descripcion}',
    );
  }
}
