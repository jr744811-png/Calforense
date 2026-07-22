import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calcforense/modelos/individuo.dart';

/// Servicio de persistencia local en el dispositivo usando [shared_preferences].
///
/// Almacena la lista completa de [Individuo] como un único String JSON en el
/// disco físico. Es la única fuente de verdad persistente: la UI mantiene una
/// lista espejo en RAM y sincroniza con este servicio tras cada cambio
/// (crear/eliminar caso o calcular/eliminar resultado).
class AlmacenamientoServicio {
  // Clave única bajo la cual se guarda el JSON en las preferencias.
  static const String _clave = 'casos_forenses';

  /// Carga y reconstruye la lista de casos desde el disco.
  /// Devuelve [] si aún no hay nada guardado.
  static Future<List<Individuo>> cargarCasos() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_clave);
    if (texto == null) return [];

    // Decodifica el JSON y mapea cada elemento a un Individuo.
    final lista = jsonDecode(texto) as List<dynamic>;
    return lista
        .map((e) => Individuo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Guarda la lista completa de casos en el disco (auto-guardado en背景).
  /// Se llama inmediatamente después de cualquier cambio en memoria.
  static Future<void> guardarCasos(List<Individuo> casos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonLista = casos.map((c) => c.toJson()).toList();
    await prefs.setString(_clave, jsonEncode(jsonLista));
  }

  /// Inserta o actualiza un caso concreto dentro del listado persistido.
  /// Útil para guardar un resultado de forma aislada (p. ej. desde la
  /// pantalla de cálculo) sin tener que pasar la lista completa.
  static Future<void> actualizarCaso(Individuo individuo) async {
    final casos = await cargarCasos();
    final idx = casos.indexWhere((c) => c.id == individuo.id);
    if (idx >= 0) {
      casos[idx] = individuo; // reemplaza la versión anterior
    } else {
      casos.add(individuo); // lo agrega si no existía
    }
    await guardarCasos(casos);
  }

  /// Elimina por completo la data persistida (utilidad de mantenimiento).
  static Future<void> limpiar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clave);
  }
}
