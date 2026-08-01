import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calcforense/Interfaz/detalle_caso_screen.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';

/// Pantalla que lista todos los casos guardados en el dispositivo.
///
/// Permite navegar al detalle de un caso, eliminarlo o renombrarlo.
/// La lista se sincroniza con el disco físico al entrar y tras cada cambio.
class CasosRegistradosScreen extends StatefulWidget {
  const CasosRegistradosScreen({super.key});

  @override
  State<CasosRegistradosScreen> createState() => _CasosRegistradosScreenState();
}

class _CasosRegistradosScreenState extends State<CasosRegistradosScreen> {
  List<Individuo> _casos = [];

  /// Ciclo de vida inicial: carga la lista de casos desde el disco al entrar.
  @override
  void initState() {
    super.initState();
    _cargarCasos();
  }

  /// Obtiene la lista actualizada de casos desde el almacenamiento local.
  ///
  /// Realiza una lectura asíncrona del archivo JSON y actualiza el
  /// estado local con `setState` para refrescar el [ListView].
  Future<void> _cargarCasos() async {
    final casos = await AlmacenamientoServicio.cargarCasos();
    setState(() => _casos = casos);
  }

  /// Elimina un caso tanto de la memoria en RAM como del disco físico.
  ///
  /// Flujo:
  /// 1. Muestra un [AlertDialog] de confirmación al usuario.
  /// 2. Si confirma, llama a [AlmacenamientoServicio.eliminarCaso].
  /// 3. Recarga la lista desde disco para reflejar el cambio.
  /// 4. Informa el éxito o fracaso mediante [SnackBar].
  Future<void> _eliminarCaso(Individuo caso) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar caso'),
        content:
            Text('¿Eliminar "${caso.id}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    try {
      await AlmacenamientoServicio.eliminarCaso(caso.id);
      await _cargarCasos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al eliminar el caso.')),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Caso "${caso.id}" eliminado.')),
      );
    }
  }

  /// Permite cambiar el nombre (ID) de un caso existente y actualiza el disco.
  ///
  /// Flujo:
  /// 1. Muestra un diálogo con un [TextField] pre-llenado con el ID actual.
  /// 2. Si el usuario confirma con un ID diferente y no vacío, se renombra.
  /// 3. Actualiza el disco físico mediante [AlmacenamientoServicio.renombrarCaso].
  /// 4. Recarga la lista para reflejar el nuevo nombre.
  ///
  /// El [TextEditingController] se libera en todas las rutas de salida.
  /// Permite cambiar el nombre (ID) de un caso existente de forma segura.
  ///
  /// Se aplica el patrón de ciclo de vida seguro:
  /// 1. Ocultar el teclado explícitamente.
  /// 2. Esperar el fin de la animación del modal.
  /// 3. Validar el contexto antes de notificar o guardar.
  Future<void> _renombrarCaso(Individuo caso) async {
    final controller = TextEditingController(text: caso.id);

    final nuevoId = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Renombrar caso'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nuevo ID',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
            onSubmitted: (v) {
              // Ocultamos el teclado antes de solicitar el cierre de la ruta
              SystemChannels.textInput.invokeMethod('TextInput.hide');
              Navigator.pop(dialogContext, v.trim());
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

    // SOLUCIÓN PRAGMÁTICA:
    // Damos tiempo a que el diálogo desaparezca visualmente (300ms)
    // antes de liberar la memoria de su controlador de texto.
    await Future.delayed(const Duration(milliseconds: 300));
    controller.dispose();

    // Early return (retorno temprano) para mantener el código plano y sin anidamientos.
    // Si el usuario canceló, lo dejó vacío o puso el mismo nombre, detenemos la ejecución.
    if (nuevoId == null || nuevoId.isEmpty || nuevoId == caso.id) {
      return;
    }

    // Verificación de widget montado exigida por el Linter
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Renombrando a "$nuevoId"...')),
    );

    try {
      // Proceso de E/S desacoplado
      await AlmacenamientoServicio.renombrarCaso(caso.id, nuevoId);

      // Actualizamos la lista visual sincronizando con la caché
      await _cargarCasos();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Caso renombrado a "$nuevoId".')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al renombrar el caso.')),
      );
    }
  }

  @override

  /// Renderiza la lista de casos guardados con opciones de renombrar y eliminar.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Casos Registrados'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _casos.isEmpty
          ? const Center(
              child: Text(
                'No hay casos registrados.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _casos.length,
              itemBuilder: (context, index) {
                final caso = _casos[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.indigo),
                    title: Text(caso.id),
                    subtitle: Text(
                      '${caso.historialCalculos.length} cálculo(s) • ${_formatearFecha(caso.fechaCreacion)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Renombrar',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _renombrarCaso(caso),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _eliminarCaso(caso),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetalleCasoScreen(individuo: caso),
                        ),
                      ).then((_) {
                        // Recargamos la lista desde disco por si el caso cambió.
                        if (mounted) _cargarCasos();
                      });
                    },
                  ),
                );
              },
            ),
    );
  }

  /// Formatea una fecha a dd/mm/aaaa.
  ///
  /// Aplica relleno con ceros a día y mes para garantizar siempre dos dígitos.
  String _formatearFecha(DateTime f) {
    final dia = f.day.toString().padLeft(2, '0');
    final mes = f.month.toString().padLeft(2, '0');
    return '$dia/$mes/${f.year}';
  }
}
