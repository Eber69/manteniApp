import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../models/equipo_model.dart';
import '../../models/reporte_model.dart';
import '../../models/mantenimiento_model.dart';
import '../../widgets/notification_button.dart';
import '../../services/notification_service.dart';
import 'completar_mantenimiento_screen.dart';

class TecnicoHomeScreen extends StatelessWidget {
  const TecnicoHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final dataProvider = Provider.of<DataProvider>(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel de Técnico'),
          actions: [
            const NotificationButton(),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final confirmar = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Cerrar Sesión'),
                    content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Cerrar Sesión'),
                      ),
                    ],
                  ),
                );
                
                if (confirmar == true) {
                  await authProvider.logout();
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.build_circle), text: 'Equipos'),
              Tab(icon: Icon(Icons.report_problem), text: 'Reportes'),
              Tab(icon: Icon(Icons.settings_suggest), text: 'Mantenimientos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildEquiposTab(context, dataProvider),
            _buildReportesTab(context, authProvider, dataProvider),
            _buildMantenimientosTab(context, authProvider, dataProvider),
          ],
        ),
      ),
    );
  }

  // ==================== TAB EQUIPOS ====================
  
  Widget _buildEquiposTab(BuildContext context, DataProvider dataProvider) {
    return StreamBuilder<List<Equipo>>(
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
    );
  }

  Widget _buildEquipoCard(BuildContext context, Equipo equipo) {
    Color estadoColor;
    IconData iconoEquipo = _getIconoEquipo(equipo.imagenUrl ?? 'build_circle');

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

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarDetalleEquipo(context, equipo),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconoEquipo, size: 32, color: Colors.blue.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      equipo.nombre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${equipo.marca} - ${equipo.modelo}',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ubicación: ${equipo.ubicacion}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: estadoColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: estadoColor),
                ),
                child: Text(
                  equipo.estado.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: estadoColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              Text('Tipo: ${equipo.tipo}'),
              Text('Marca: ${equipo.marca}'),
              Text('Modelo: ${equipo.modelo}'),
              Text('Serie: ${equipo.numeroSerie}'),
              Text('Ubicación: ${equipo.ubicacion}'),
              Text('Estado: ${equipo.estado}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // ==================== TAB REPORTES ====================
  
  Widget _buildReportesTab(BuildContext context, AuthProvider authProvider, DataProvider dataProvider) {
    return StreamBuilder<List<ReporteFalla>>(
      stream: dataProvider.obtenerReportes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final reportes = snapshot.data ?? [];

        if (reportes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.report_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('No hay reportes', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reportes.length,
          itemBuilder: (context, index) {
            final reporte = reportes[index];
            return _buildReporteCard(context, reporte, dataProvider);
          },
        );
      },
    );
  }

  Widget _buildReporteCard(BuildContext context, ReporteFalla reporte, DataProvider dataProvider) {
    Color prioridadColor = _getPrioridadColor(reporte.prioridad);
    Color estadoColor = _getEstadoColor(reporte.estado);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarCambiarEstado(context, reporte, dataProvider),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: prioridadColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: prioridadColor),
                    ),
                    child: Text(
                      reporte.prioridad.toUpperCase(),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: prioridadColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: estadoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: estadoColor),
                    ),
                    child: Text(
                      reporte.estado.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: estadoColor),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('dd/MM/yyyy').format(reporte.fechaReporte),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                reporte.titulo,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.build_circle, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    reporte.equipoNombre,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Por: ${reporte.reportadoPorNombre}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarCambiarEstado(BuildContext context, ReporteFalla reporte, DataProvider dataProvider) {
    String nuevoEstado = reporte.estado;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Estado del Reporte'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Text('Pendiente'),
                  value: 'pendiente',
                  groupValue: nuevoEstado,
                  onChanged: (value) => setState(() => nuevoEstado = value!),
                ),
                RadioListTile<String>(
                  title: const Text('En Proceso'),
                  value: 'en_proceso',
                  groupValue: nuevoEstado,
                  onChanged: (value) => setState(() => nuevoEstado = value!),
                ),
                RadioListTile<String>(
                  title: const Text('Resuelto'),
                  value: 'resuelto',
                  groupValue: nuevoEstado,
                  onChanged: (value) => setState(() => nuevoEstado = value!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await dataProvider.actualizarReporte(reporte.id, {
                  'estado': nuevoEstado,
                  if (nuevoEstado == 'resuelto') 'fechaResolucion': DateTime.now(),
                });

                // ✅ SI SE RESOLVIÓ: Notificar al usuario + todos los admins
                if (nuevoEstado == 'resuelto') {
                  // 1. Notificar al usuario que creó el reporte
                  await NotificationService().notificarReporteResuelto(
                    userId: reporte.reportadoPor,
                    equipoNombre: reporte.equipoNombre,
                    reporteId: reporte.id,
                  );

                  // 2. Notificar a todos los admins
                  final usuarios = await FirebaseFirestore.instance
                      .collection('users')
                      .where('rol', isEqualTo: 'admin')
                      .get();

                  for (var doc in usuarios.docs) {
                    await NotificationService().notificarReporteResuelto(
                      userId: doc.id,
                      equipoNombre: reporte.equipoNombre,
                      reporteId: reporte.id,
                    );
                  }
                }

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Estado actualizado'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  // ==================== TAB MANTENIMIENTOS ====================
  
  Widget _buildMantenimientosTab(BuildContext context, AuthProvider authProvider, DataProvider dataProvider) {
    final uid = authProvider.usuario?.uid ?? '';

    return StreamBuilder<List<Mantenimiento>>(
      stream: dataProvider.obtenerMantenimientosPorTecnico(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final mantenimientos = snapshot.data ?? [];

        if (mantenimientos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.settings_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('No tienes mantenimientos asignados', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mantenimientos.length,
          itemBuilder: (context, index) {
            final mantenimiento = mantenimientos[index];
            return _buildMantenimientoCard(context, mantenimiento);
          },
        );
      },
    );
  }

  Widget _buildMantenimientoCard(BuildContext context, Mantenimiento mantenimiento) {
    Color estadoColor = mantenimiento.estado == 'programado' ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: estadoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: estadoColor),
                  ),
                  child: Text(
                    mantenimiento.estado.toUpperCase(),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: estadoColor),
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd/MM/yyyy').format(mantenimiento.fechaProgramada),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              mantenimiento.equipoNombre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              mantenimiento.descripcion,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            // Botón para completar (solo si está programado)
            if (mantenimiento.estado == 'programado') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CompletarMantenimientoScreen(mantenimiento: mantenimiento),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Completar Mantenimiento'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==================== HELPERS ====================
  
  IconData _getIconoEquipo(String iconoNombre) {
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

  Color _getPrioridadColor(String prioridad) {
    switch (prioridad) {
      case 'baja':
        return Colors.green;
      case 'media':
        return Colors.orange;
      case 'alta':
        return Colors.red;
      case 'critica':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'resuelto':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}