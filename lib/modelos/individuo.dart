import 'package:calcforense/logica/formula_lamendin.dart';

/// Modelo de dominio que representa un caso pericial: un individuo a analizar.
///
/// Vive en la capa de [modelos] y NO conoce la interfaz ni el almacenamiento,
/// respetando la separación de responsabilidades. Incluye serialización
/// JSON para poder persistir el caso en el disco del dispositivo.
class Individuo {
  /// Identificador único del caso (ej: 'cuerpo_01').
  final String id;

  /// Fecha y hora en que se creó el caso.
  final DateTime fechaCreacion;

  // --- Espacio de memoria reservado para el resultado forense del método ---
  ResultadoLamendin? resultadoLamendin;

  /// Constructor del individuo.
  /// [fechaCreacion] es opcional; si no se envía se usa la fecha actual.
  Individuo({
    required this.id,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  /// Getter que indica si el caso ya fue procesado por al menos un método.
  /// Se usa para habilitar el informe global y mostrar indicadores.
  bool get tieneResultados => resultadoLamendin != null;

  // ----- Serialización JSON (persistencia local) -----

  /// Convierte el individuo a un mapa JSON para guardarlo como texto.
  Map<String, dynamic> toJson() => {
        'id': id,
        'fechaCreacion': fechaCreacion.toIso8601String(),
        // El resultado puede ser null; se serializa condicionalmente.
        'resultadoLamendin': resultadoLamendin?.toJson(),
      };

  /// Reconstruye un individuo desde un mapa JSON leído del disco.
  factory Individuo.fromJson(Map<String, dynamic> json) {
    return Individuo(
      id: json['id'] as String,
      fechaCreacion: DateTime.parse(json['fechaCreacion'] as String),
    )..resultadoLamendin = json['resultadoLamendin'] != null
        ? ResultadoLamendin.fromJson(json['resultadoLamendin'] as Map<String, dynamic>)
        : null;
  }
}
