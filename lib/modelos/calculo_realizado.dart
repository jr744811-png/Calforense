import 'package:calcforense/modelos/resultado_lamendin.dart';

/// Envuelve un cálculo forense realizado sobre un [Individuo].
///
/// Permite llevar un historial con tipo de método, fecha y resultado,
/// independientemente de qué método se haya usado.
/// Actualmente se especializa en resultados de tipo [ResultadoLamendin].
class CalculoRealizado {
  /// Identificador del método aplicado (ej: 'Lamendin', 'Suchey-Brooks', ...).
  final String metodo;

  /// Fecha y hora en que se ejecutó el cálculo.
  final DateTime fecha;

  /// Resultado concreto del cálculo, dependiente del método utilizado.
  final ResultadoLamendin resultado;

  /// Constructor principal del wrapper de cálculo.
  CalculoRealizado({
    required this.metodo,
    required this.fecha,
    required this.resultado,
  });

  // ----- Serialización JSON -----

  /// Convierte este cálculo a un mapa JSON para persistencia local.
  Map<String, dynamic> toJson() => {
        'metodo': metodo,
        'fecha': fecha.toIso8601String(),
        'resultado': resultado.toJson(),
      };

  /// Reconstruye un [CalculoRealizado] desde JSON leído del disco.
  factory CalculoRealizado.fromJson(Map<String, dynamic> json) {
    return CalculoRealizado(
      metodo: json['metodo'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      resultado: ResultadoLamendin.fromJson(
          json['resultado'] as Map<String, dynamic>),
    );
  }
}
