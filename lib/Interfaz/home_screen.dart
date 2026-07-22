import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:calcforense/Interfaz/lamendin_screen.dart';
import 'package:calcforense/Interfaz/resultados_globales_screen.dart';
import 'package:calcforense/modelos/individuo.dart';
import 'package:calcforense/servicios/almacenamiento_servicio.dart';

/// Panel principal unificado de la aplicación.
///
/// Es un [StatefulWidget] que centraliza TODA la gestión de casos en memoria
/// RAM y sincroniza con el disco mediante [AlmacenamientoServicio]:
///  - Registro de casos (persistidos).
///  - Historial en pantalla con selección y eliminación.
///  - "Modo Libre" (sin caso activo => cálculos volátiles).
///  - Acceso rápido al informe global y al Método Lamendin.
class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controlador del campo de registro. Se libera en dispose() para evitar fugas.
  final TextEditingController _idCtrl = TextEditingController();

  // Lista espejo en RAM de lo que hay persistido en disco.
  List<Individuo> _casos = [];

  // Caso activo en memoria. null => "Modo Libre" (resultados volátiles).
  Individuo? _individuoActivo;

  @override
  void initState() {
    super.initState();
    // Carga los casos desde el disco al iniciar la pantalla.
    _cargarCasos();
  }

  /// Carga la lista de casos desde el almacenamiento local al iniciar.
  Future<void> _cargarCasos() async {
    final casos = await AlmacenamientoServicio.cargarCasos();
    setState(() {
      _casos = casos;
    });
  }

  /// Registra un nuevo caso, lo persiste y limpia el controlador para liberar
  /// la memoria del String escrito. Lo activa para uso inmediato.
  Future<void> _registrarCaso() async {
    final id = _idCtrl.text.trim();
    if (id.isEmpty) return; // no permitimos IDs vacíos

    final nuevo = Individuo(id: id);
    setState(() {
      _casos.add(nuevo);
      _individuoActivo = nuevo;
      _idCtrl.clear(); // libera inmediatamente la RAM del texto
    });
    // Auto-guardado en segundo plano (write-through) en el disco físico.
    await AlmacenamientoServicio.guardarCasos(_casos);
  }

  /// Elimina un caso de la memoria RAM y del disco.
  /// Si era el caso activo, resetea la variable para liberar esa RAM.
  Future<void> _eliminarCaso(Individuo individuo) async {
    setState(() {
      _casos.removeWhere((c) => c.id == individuo.id);
      if (_individuoActivo?.id == individuo.id) {
        _individuoActivo = null; // limpieza inmediata de RAM activa
      }
    });
    await AlmacenamientoServicio.guardarCasos(_casos);
  }

  /// Selecciona un caso del historial como activo (pone su referencia en RAM).
  void _seleccionarCaso(Individuo individuo) {
    setState(() {
      _individuoActivo = individuo;
    });
  }

  /// Elimina SOLO el resultado Lamendin del caso activo, liberando ese espacio
  /// de memoria, y persiste el cambio en el disco.
  Future<void> _eliminarResultado() async {
    if (_individuoActivo == null) return;
    setState(() {
      _individuoActivo!.resultadoLamendin = null;
    });
    await AlmacenamientoServicio.guardarCasos(_casos);
  }

  /// Entra en "Modo Libre": asegura que no haya caso activo en RAM.
  void _entrarModoLibre() {
    setState(() {
      _individuoActivo = null;
    });
  }

  @override
  void dispose() {
    // Libera el controlador y evita memory leaks al destruir la pantalla.
    _idCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ¿El caso activo ya tiene un resultado calculado?
    final yaCalculado = _individuoActivo?.resultadoLamendin != null;
    // ¿Hay un caso activo seleccionado?
    final hayActivo = _individuoActivo != null;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(FontAwesomeIcons.skull, size: 24, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'CalcForense',
              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Botón de Informe Global (parte SUPERIOR de la pantalla) ---
            ElevatedButton.icon(
              // Habilitado solo si hay caso activo Y ya fue calculado.
              onPressed: (hayActivo && yaCalculado)
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ResultadosGlobalesScreen(individuo: _individuoActivo!),
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.assessment),
              label: const Text('Ver Informe Global', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 8,
              ),
            ),
            const SizedBox(height: 12),
            // --- Modo Libre ---
            OutlinedButton.icon(
              onPressed: _entrarModoLibre,
              icon: const Icon(Icons.flash_on),
              label:
                  const Text('Ingresar sin registrar caso (Modo Libre)'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 24),

            // --- Sección de Registro ---
            const Text(
              'Registrar Nuevo Caso',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _idCtrl,
              decoration: const InputDecoration(
                labelText: "ID del caso (ej: cuerpo_01)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
              onSubmitted: (_) => _registrarCaso(),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _registrarCaso,
              icon: const Icon(Icons.add),
              label: const Text('Registrar Caso', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 24),

            // --- Historial de casos en pantalla ---
            const Text(
              'Historial de Casos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _casos.isEmpty
                ? const Center(
                    child: Text(
                      'Aún no hay casos registrados.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _casos.length,
                    itemBuilder: (context, index) {
                      final c = _casos[index];
                      final esActivo = _individuoActivo?.id == c.id;
                      return Card(
                        color: esActivo ? Colors.blue.shade50 : null,
                        child: ListTile(
                          leading: Icon(
                            esActivo ? Icons.check_circle : Icons.person,
                            color: esActivo ? Colors.blue : Colors.indigo,
                          ),
                          title: Text(c.id),
                          subtitle: Text(
                            c.tieneResultados ? 'Procesado' : 'Pendiente',
                          ),
                          // Tocar el caso lo selecciona como activo.
                          onTap: () => _seleccionarCaso(c),
                          // Botón de eliminar caso.
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminarCaso(c),
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 24),

            // --- Lista de Métodos Forenses ---
            const Text(
              'Métodos Forenses',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                // Si no hay caso activo => Modo Libre (objeto temporal volátil).
                final esLibre = _individuoActivo == null;
                final individuo = esLibre
                    ? Individuo(id: 'modo_libre')
                    : _individuoActivo!;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LamendinScreen(
                      individuo: individuo,
                      modoLibre: esLibre,
                    ),
                  ),
                );
              },
              icon: FaIcon(FontAwesomeIcons.tooth),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Método Lamendin', style: TextStyle(fontSize: 18)),
                  // Check verde si ya fue calculado para el caso activo.
                  if (yaCalculado) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle, color: Colors.green),
                  ],
                ],
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 10,
              ),
            ),
            // Botón para borrar SOLO el resultado del método (si existe).
            if (yaCalculado)
              TextButton.icon(
                onPressed: _eliminarResultado,
                icon: const Icon(Icons.refresh, color: Colors.red),
                label: const Text(
                  'Eliminar Resultado',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
