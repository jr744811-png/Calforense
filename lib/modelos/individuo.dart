import 'package:calcforense/modelos/calculo_realizado.dart';
import 'package:calcforense/modelos/resultado_lamendin.dart';

/// Modelo de dominio que representa un caso pericial (un individuo a analizar).
///
/// Centraliza el historial de cálculos realizados y los resultados
/// por método. No conoce la interfaz ni el almacenamiento, respetando
/// la separación de responsabilidades.
class Individuo {
  /// Identificador único del caso (ej: 'cuerpo_01').
  final String id;

  /// Fecha y hora en que se creó el caso.
  final DateTime fechaCreacion;

  /// Historial completo de cálculos realizados sobre este individuo.
  List<CalculoRealizado> historialCalculos;

  /// Resultados de los métodos aplicados a este caso, indexados
  /// por nombre de método (ej: 'Lamendin', 'SucheyBrooks').
  ///
  /// Cada entrada almacena el resultado más reciente de ese método
  /// para este caso. El valor es un [Map] con las claves del
  /// resultado serializado, lo que permite flexibilidad para
  /// distintos tipos de métodos forenses.
  Map<String, dynamic> resultados;

  Individuo({
    required this.id,
    DateTime? fechaCreacion,
    List<CalculoRealizado>? historialCalculos,
    Map<String, dynamic>? resultados,
  })  : fechaCreacion = fechaCreacion ?? DateTime.now(),
        historialCalculos = historialCalculos ?? [],
        resultados = resultados ?? {};

  /// Indica si el caso tiene al menos un cálculo registrado.
  bool get tieneResultados => historialCalculos.isNotEmpty;

  /// Acceso rápido al último cálculo del método Lamendin, si existe.
  ResultadoLamendin? get ultimoResultadoLamendin {
    final lam = historialCalculos.where((c) => c.metodo == 'Lamendin').toList();
    return lam.isEmpty ? null : lam.last.resultado;
  }

  // ----- Serialización JSON -----

  /// Convierte este individuo a un mapa JSON serializable para persistencia.
  ///
  /// Incluye el identificador, fecha de creación, el historial completo
  /// de cálculos serializados y el mapa de [resultados].
  Map<String, dynamic> toJson() => {
        'id': id,
        'fechaCreacion': fechaCreacion.toIso8601String(),
        'historialCalculos': historialCalculos.map((c) => c.toJson()).toList(),
        'resultados': resultados,
      };

  /// Reconstruye un [Individuo] desde un mapa JSON leído del disco.
  ///
  /// Restaura el identificador, la fecha de creación, todos los cálculos
  /// del historial y el mapa de [resultados] a partir de sus
  /// representaciones JSON.
  factory Individuo.fromJson(Map<String, dynamic> json) {
    return Individuo(
      id: json['id'] as String,
      fechaCreacion: DateTime.parse(json['fechaCreacion'] as String),
      historialCalculos: (json['historialCalculos'] as List<dynamic>)
          .map((e) => CalculoRealizado.fromJson(e as Map<String, dynamic>))
          .toList(),
      resultados: Map<String, dynamic>.from(
          json['resultados'] as Map<String, dynamic>? ?? {}),
    );
  }
}
