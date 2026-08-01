import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:calcforense/modelos/individuo.dart';

/// Servicio pragmático de persistencia local en formato JSON.
///
/// Principios aplicados:
/// 1. Mantiene una caché en memoria RAM para respuesta inmediata de la UI.
/// 2. Memoriza la ruta del directorio para evitar consultas repetitivas al SO.
class AlmacenamientoServicio {
  static const String _nombreArchivo = 'casos_forenses.json';

  /// Caché en memoria RAM de los casos registrados.
  static List<Individuo> casosRegistrados = [];

  /// Indicador de carga inicial desde el disco.
  static bool _cacheCargada = false;

  /// Ruta en disco memorizada para optimizar el rendimiento de E/S.
  static String? _rutaCacheada;

  /// Obtiene la ruta física del archivo JSON, consultando al SO una sola vez.
  static Future<String> _obtenerRutaArchivo() async {
    if (_rutaCacheada != null) return _rutaCacheada!;

    final directorio = await getApplicationDocumentsDirectory();
    await directorio.create(recursive: true);
    _rutaCacheada = '${directorio.path}/$_nombreArchivo';
    return _rutaCacheada!;
  }

  /// Carga los casos guardados desde el archivo local hacia la memoria RAM.
  static Future<List<Individuo>> cargarCasos() async {
    if (_cacheCargada) {
      return List<Individuo>.from(casosRegistrados);
    }

    try {
      final ruta = await _obtenerRutaArchivo();
      final archivo = File(ruta);

      if (await archivo.exists()) {
        final contenido = await archivo.readAsString();
        if (contenido.trim().isNotEmpty) {
          final listaJson = jsonDecode(contenido) as List<dynamic>;
          casosRegistrados = listaJson
              .map((e) => Individuo.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('AlmacenamientoServicio: Error al cargar casos: $e');
      casosRegistrados = [];
    } finally {
      _cacheCargada = true;
    }

    return List<Individuo>.from(casosRegistrados);
  }

  /// Serializa y escribe la lista completa de casos en el archivo JSON.
  static Future<void> guardarCasos(List<Individuo> casos) async {
    try {
      casosRegistrados = List<Individuo>.from(casos);
      final ruta = await _obtenerRutaArchivo();
      final jsonLista = casosRegistrados.map((c) => c.toJson()).toList();
      final jsonString = jsonEncode(jsonLista);
      final archivo = File(ruta);

      await archivo.writeAsString(jsonString, mode: FileMode.write);
    } catch (e) {
      debugPrint('AlmacenamientoServicio: Error al guardar en disco: $e');
      rethrow;
    }
  }

  /// Crea un nuevo caso pericial verificando que no existan duplicados.
  static Future<Individuo> crearCaso(String id) async {
    await cargarCasos();

    // Verificación explícita de duplicados (insensible a mayúsculas/minúsculas)
    final existe =
        casosRegistrados.any((c) => c.id.toLowerCase() == id.toLowerCase());
    if (existe) {
      throw Exception('El caso "$id" ya existe.');
    }

    final nuevoCaso = Individuo(id: id);
    casosRegistrados.add(nuevoCaso);
    await guardarCasos(casosRegistrados);
    return nuevoCaso;
  }

  /// Renombra un caso existente manteniendo su historial previo.
  static Future<void> renombrarCaso(String idViejo, String idNuevo) async {
    await cargarCasos();
    final idx = casosRegistrados.indexWhere((c) => c.id == idViejo);
    if (idx < 0) return;

    casosRegistrados[idx] = Individuo(
      id: idNuevo,
      fechaCreacion: casosRegistrados[idx].fechaCreacion,
      historialCalculos: casosRegistrados[idx].historialCalculos,
      resultados: Map<String, dynamic>.from(casosRegistrados[idx].resultados),
    );

    await guardarCasos(casosRegistrados);
  }

  /// Elimina un caso del registro según su identificador.
  static Future<void> eliminarCaso(String id) async {
    await cargarCasos();
    casosRegistrados.removeWhere((c) => c.id == id);
    await guardarCasos(casosRegistrados);
  }

  /// Actualiza un caso existente o lo añade si no se encuentra en la lista.
  static Future<void> actualizarCaso(Individuo individuo) async {
    await cargarCasos();
    final idx = casosRegistrados.indexWhere((c) => c.id == individuo.id);
    if (idx >= 0) {
      casosRegistrados[idx] = individuo;
    } else {
      casosRegistrados.add(individuo);
    }
    await guardarCasos(casosRegistrados);
  }
}
