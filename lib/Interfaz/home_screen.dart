// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calcforense/Interfaz/casos_registrados_screen.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';
import 'package:calcforense/Interfaz/seleccion_metodo_screen.dart';

/// Pantalla principal de la aplicación.
/// Actúa como el contenedor (Clase) que Flutter busca al iniciar la app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Método tutorizado para mostrar el diálogo de registro y guardar datos.
  /// Ahora se encuentra dentro del Estado de la pantalla, lo que permite
  /// que los botones de la interfaz lo invoquen correctamente.
  /// Muestra el diálogo para registrar un caso con validación de nombres duplicados.
  Future<void> _mostrarDialogoRegistro(BuildContext context) async {
    final controller = TextEditingController();

    // 1. Mostrar el diálogo modal de entrada
    final String? id = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Registrar Caso'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'ID del caso (ej: cuerpo01)',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
            onSubmitted: (val) {
              SystemChannels.textInput.invokeMethod('TextInput.hide');
              Navigator.pop(dialogContext, val.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                SystemChannels.textInput.invokeMethod('TextInput.hide');
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                SystemChannels.textInput.invokeMethod('TextInput.hide');
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    // 2. Control pragmático del ciclo de vida del controlador
    await Future.delayed(const Duration(milliseconds: 300));
    controller.dispose();

    // Si el usuario canceló o dejó el campo vacío, se interrumpe el flujo
    if (id == null || id.isEmpty) return;
    if (!context.mounted) return;

    try {
      // 3. Cargar lista de casos guardados previamente
      final casosExistentes = await AlmacenamientoServicio.cargarCasos();

      // 4. VALIDACIÓN DE DUPLICADOS:
      // Compara ignorando mayúsculas/minúsculas para evitar 'cuerpo01' y 'CUERPO01'
      final yaExiste = casosExistentes.any(
        (c) => c.id.trim().toLowerCase() == id.toLowerCase(),
      );

      if (yaExiste) {
        if (!context.mounted) return;
        // Mostrar alerta al usuario solicitando ingresar un nombre distinto
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'El nombre de caso "$id" ya existe. Por favor ingrese un nombre diferente.',
            ),
            backgroundColor: Colors.orange.shade800,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }

      // 5. Persistencia si el caso no existe
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Guardando caso "$id"...')),
      );

      await AlmacenamientoServicio.crearCaso(id);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Caso "$id" registrado con éxito.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar el caso en disco.')),
      );
    }
  }

  /// Construcción de la interfaz gráfica (UI).
  /// Aquí vinculamos los botones con las acciones correspondientes.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CalcForense',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.calculate, size: 60, color: Colors.indigo),
            const SizedBox(height: 15),
            const Text(
              'Sistema de Gestión Pericial',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // --- Botón 1: Modo Libre ---
            // --- Botón 1: Modo Libre ---
            ElevatedButton.icon(
              onPressed: () {
                // Enrutamos hacia la pantalla de selección, activando explícitamente el Modo Libre
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SeleccionMetodoScreen(
                      individuo: Individuo(id: 'modo_libre'),
                      modoLibre: true,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.flash_on),
              label: const Text('Ingresar sin registrar caso (Modo Libre)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 16),

            // --- Botón 2: Registrar Nuevo Caso ---
            ElevatedButton.icon(
              // Invocación directa a nuestro método interno
              onPressed: () => _mostrarDialogoRegistro(context),
              icon: const Icon(Icons.add_circle),
              label: const Text('Registrar Nuevo Caso'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 16),

            // --- Botón 3: Ver Casos Registrados ---
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CasosRegistradosScreen()),
                );
              },
              icon: const Icon(Icons.list),
              label: const Text('Ver Casos Registrados'),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ),
      ),
    );
  }
}
