import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/equipo_model.dart';
import 'package:intl/intl.dart';
import '../historial_equipo_screen.dart';

class GestionarEquiposScreen extends StatelessWidget {
  const GestionarEquiposScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Equipos'),
      ),
      body: StreamBuilder<List<Equipo>>(
        stream: dataProvider.obtenerEquipos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final equipos = snapshot.data ?? [];

          if (equipos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.build_circle_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No hay equipos registrados', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Toca el botón + para agregar uno', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: equipos.length,
            itemBuilder: (context, index) {
              final equipo = equipos[index];
              return _buildEquipoCard(context, equipo);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CrearEquipoScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Equipo'),
      ),
    );
  }

  Widget _buildEquipoCard(BuildContext context, Equipo equipo) {
    Color estadoColor;
    switch (equipo.estado) {
      case 'activo':
        estadoColor = Colors.green;
        break;
      case 'mantenimiento':
        estadoColor = Colors.orange;
        break;
      case 'fuera_servicio':
        estadoColor = Colors.red;
        break;
      default:
        estadoColor = Colors.grey;
    }

    // Obtener icono del equipo
    IconData iconoEquipo = _getIconoEquipo(equipo.imagenUrl ?? 'build_circle');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarDetalleEquipo(context, equipo),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono del equipo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconoEquipo, size: 40, color: Colors.blue.shade700),
              ),
              const SizedBox(width: 16),
              // Información
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(equipo.nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${equipo.marca} - ${equipo.modelo}', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    Text('Ubicación: ${equipo.ubicacion}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: estadoColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: estadoColor),
                      ),
                      child: Text(
                        equipo.estado.toUpperCase(),
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: estadoColor),
                      ),
                    ),
                  ],
                ),
              ),
              // Menú
              PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'eliminar',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Eliminar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'eliminar') _confirmarEliminar(context, equipo);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _getIconoEquipo(String iconoNombre) {
    switch (iconoNombre) {
      case 'computer':
        return Icons.computer;
      case 'print':
        return Icons.print;
      case 'router':
        return Icons.router;
      case 'phone_android':
        return Icons.phone_android;
      case 'tablet':
        return Icons.tablet;
      case 'tv':
        return Icons.tv;
      case 'camera':
        return Icons.camera_alt;
      case 'headset':
        return Icons.headset;
      case 'keyboard':
        return Icons.keyboard;
      case 'mouse':
        return Icons.mouse;
      case 'speaker':
        return Icons.speaker;
      case 'scanner':
        return Icons.scanner;
      case 'hvac':
        return Icons.hvac;
      case 'bolt':
        return Icons.bolt;
      case 'plumbing':
        return Icons.plumbing;
      default:
        return Icons.build_circle;
    }
  }

  void _mostrarDetalleEquipo(BuildContext context, Equipo equipo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(equipo.nombre),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_getIconoEquipo(equipo.imagenUrl ?? 'build_circle'), size: 50, color: Colors.blue.shade700),
                ),
              ),
              const SizedBox(height: 16),
              Text('Tipo: ${equipo.tipo}'),
              Text('Marca: ${equipo.marca}'),
              Text('Modelo: ${equipo.modelo}'),
              Text('Serie: ${equipo.numeroSerie}'),
              Text('Ubicación: ${equipo.ubicacion}'),
              Text('Estado: ${equipo.estado}'),
              Text('Adquisición: ${DateFormat('dd/MM/yyyy').format(equipo.fechaAdquisicion)}'),
            ],
          ),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistorialEquipoScreen(equipo: equipo),
                ),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('Ver Historial'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Equipo equipo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Equipo'),
        content: Text('¿Eliminar "${equipo.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final dataProvider = Provider.of<DataProvider>(context, listen: false);
              try {
                await dataProvider.eliminarEquipo(equipo.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Equipo eliminado'), backgroundColor: Colors.green),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Pantalla para crear equipos con selector de iconos
class CrearEquipoScreen extends StatefulWidget {
  const CrearEquipoScreen({Key? key}) : super(key: key);

  @override
  State<CrearEquipoScreen> createState() => _CrearEquipoScreenState();
}

class _CrearEquipoScreenState extends State<CrearEquipoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _tipoController = TextEditingController();
  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _serieController = TextEditingController();
  final _ubicacionController = TextEditingController();
  
  String _estadoSeleccionado = 'activo';
  String _iconoSeleccionado = 'computer';
  bool _isLoading = false;

  // Lista de iconos disponibles
  final List<Map<String, dynamic>> _iconosDisponibles = [
    {'nombre': 'computer', 'icono': Icons.computer, 'label': 'Computadora'},
    {'nombre': 'print', 'icono': Icons.print, 'label': 'Impresora'},
    {'nombre': 'router', 'icono': Icons.router, 'label': 'Router'},
    {'nombre': 'phone_android', 'icono': Icons.phone_android, 'label': 'Teléfono'},
    {'nombre': 'tablet', 'icono': Icons.tablet, 'label': 'Tablet'},
    {'nombre': 'tv', 'icono': Icons.tv, 'label': 'Monitor/TV'},
    {'nombre': 'camera', 'icono': Icons.camera_alt, 'label': 'Cámara'},
    {'nombre': 'headset', 'icono': Icons.headset, 'label': 'Audífonos'},
    {'nombre': 'keyboard', 'icono': Icons.keyboard, 'label': 'Teclado'},
    {'nombre': 'mouse', 'icono': Icons.mouse, 'label': 'Mouse'},
    {'nombre': 'speaker', 'icono': Icons.speaker, 'label': 'Bocina'},
    {'nombre': 'scanner', 'icono': Icons.scanner, 'label': 'Escáner'},
    {'nombre': 'hvac', 'icono': Icons.hvac, 'label': 'Clima'},
    {'nombre': 'bolt', 'icono': Icons.bolt, 'label': 'Eléctrico'},
    {'nombre': 'plumbing', 'icono': Icons.plumbing, 'label': 'Plomería'},
    {'nombre': 'build_circle', 'icono': Icons.build_circle, 'label': 'Herramienta'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Equipo')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector de icono
              const Text('Selecciona un icono:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: _iconosDisponibles.length,
                  itemBuilder: (context, index) {
                    final icono = _iconosDisponibles[index];
                    final isSelected = _iconoSeleccionado == icono['nombre'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _iconoSeleccionado = icono['nombre'];
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue.shade100 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.blue : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          icono['icono'],
                          color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
                          size: 28,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _iconosDisponibles.firstWhere((i) => i['nombre'] == _iconoSeleccionado)['label'],
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del Equipo', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _tipoController,
                decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _marcaController,
                decoration: const InputDecoration(labelText: 'Marca', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _modeloController,
                decoration: const InputDecoration(labelText: 'Modelo', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _serieController,
                decoration: const InputDecoration(labelText: 'Número de Serie', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _ubicacionController,
                decoration: const InputDecoration(labelText: 'Ubicación', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _estadoSeleccionado,
                decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'activo', child: Text('Activo')),
                  DropdownMenuItem(value: 'mantenimiento', child: Text('En Mantenimiento')),
                  DropdownMenuItem(value: 'fuera_servicio', child: Text('Fuera de Servicio')),
                ],
                onChanged: (value) => setState(() => _estadoSeleccionado = value!),
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _guardarEquipo,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Crear Equipo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardarEquipo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final dataProvider = Provider.of<DataProvider>(context, listen: false);

      // Verificar que el usuario esté autenticado
      if (authProvider.usuario == null) {
        throw Exception('Usuario no autenticado');
      }

      final nuevoEquipo = Equipo(
        id: '',
        nombre: _nombreController.text,
        tipo: _tipoController.text,
        marca: _marcaController.text,
        modelo: _modeloController.text,
        numeroSerie: _serieController.text,
        fechaAdquisicion: DateTime.now(),
        ubicacion: _ubicacionController.text,
        estado: _estadoSeleccionado,
        imagenUrl: _iconoSeleccionado, // Guardamos el nombre del icono
        createdBy: authProvider.usuario!.uid,
        createdAt: DateTime.now(),
      );

      await dataProvider.crearEquipo(nuevoEquipo);

      if (!mounted) return;
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Equipo creado exitosamente'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _tipoController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _serieController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }
}