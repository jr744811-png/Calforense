import 'package:flutter/material.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/Interfaz/lamendin_screen.dart';

/// Pantalla dedicada exclusivamente a listar y seleccionar métodos forenses.
class SeleccionMetodoScreen extends StatelessWidget {
  final Individuo individuo;

  /// Bandera explícita que indica si estamos operando sin guardar en disco.
  final bool modoLibre;

  // El constructor ahora acepta modoLibre. Por defecto es false para casos registrados.
  const SeleccionMetodoScreen({
    super.key,
    required this.individuo,
    this.modoLibre = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Método'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Métodos disponibles:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // --- Opción 1: Método Lamendin ---
          Card(
            elevation: 2,
            child: ListTile(
              leading:
                  const Icon(Icons.science, color: Colors.indigo, size: 36),
              title: const Text('Método Lamendin (1992)'),
              subtitle:
                  const Text('Estimación de edad por translucidez radicular.'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                // Usamos push en lugar de pushReplacement para no romper la pila de navegación
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LamendinScreen(
                      individuo: individuo,
                      modoLibre: modoLibre,
                    ),
                  ),
                );

                // Al retornar de la pantalla de cálculo, cerramos la selección de método automáticamente
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
            ),
          ),

          const SizedBox(height: 8),

          // --- Opción 2: Método Suchey-Brooks ---
          Card(
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.accessibility_new,
                  color: Colors.teal, size: 36),
              title: const Text('Método Suchey-Brooks'),
              subtitle:
                  const Text('Análisis de cambios en la sínfisis púbica.'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Pantalla de Suchey-Brooks en construcción...')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
