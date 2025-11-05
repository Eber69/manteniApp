import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../models/equipo_model.dart';
import '../models/mantenimiento_model.dart';
import '../models/reporte_model.dart';

class HistorialEquipoScreen extends StatelessWidget {
  final Equipo equipo;
  
  const HistorialEquipoScreen({Key? key, required this.equipo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Historial: ${equipo.nombre}'),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            // Info del equipo
            Container(
              color: Colors.blue.shade50,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.build_circle, size: 32, color: Colors.blue.shade700),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          equipo.nombre,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${equipo.marca} - ${equipo.modelo}',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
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
                      color: _getEstadoColor(equipo.estado).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _getEstadoColor(equipo.estado)),
                    ),
                    child: Text(
                      equipo.estado.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _getEstadoColor(equipo.estado),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Tabs
            TabBar(
              labelColor: Colors.blue.shade700,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(icon: Icon(Icons.timeline), text: 'Línea de Tiempo'),
                Tab(icon: Icon(Icons.build), text: 'Mantenimientos'),
                Tab(icon: Icon(Icons.report_problem), text: 'Reportes'),
              ],
            ),
            
            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  _buildLineaTiempo(context, dataProvider),
                  _buildMantenimientos(context, dataProvider),
                  _buildReportes(context, dataProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== LÍNEA DE TIEMPO ====================
  
  Widget _buildLineaTiempo(BuildContext context, DataProvider dataProvider) {
    return StreamBuilder<List<Mantenimiento>>(
      stream: dataProvider.obtenerMantenimientosPorEquipo(equipo.id),
      builder: (context, mantenimientosSnapshot) {
        return StreamBuilder<List<ReporteFalla>>(
          stream: dataProvider.obtenerReportesPorEquipo(equipo.id),
          builder: (context, reportesSnapshot) {
            if (mantenimientosSnapshot.connectionState == ConnectionState.waiting ||
                reportesSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final mantenimientos = mantenimientosSnapshot.data ?? [];
            final reportes = reportesSnapshot.data ?? [];

            // Crear lista combinada de eventos
            List<Map<String, dynamic>> eventos = [];

            // Agregar mantenimientos
            for (var mantenimiento in mantenimientos) {
              eventos.add({
                'tipo': 'mantenimiento',
                'fecha': mantenimiento.fechaRealizada ?? mantenimiento.fechaProgramada,
                'data': mantenimiento,
              });
            }

            // Agregar reportes
            for (var reporte in reportes) {
              eventos.add({
                'tipo': 'reporte',
                'fecha': reporte.fechaReporte,
                'data': reporte,
              });
            }

            // Ordenar por fecha (más reciente primero)
            eventos.sort((a, b) => (b['fecha'] as DateTime).compareTo(a['fecha'] as DateTime));

            if (eventos.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 80, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text('No hay historial para este equipo', 
                         style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: eventos.length,
              itemBuilder: (context, index) {
                final evento = eventos[index];
                return _buildEventoLineaTiempo(evento, index == eventos.length - 1);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEventoLineaTiempo(Map<String, dynamic> evento, bool isLast) {
    final tipo = evento['tipo'];
    final fecha = evento['fecha'] as DateTime;

    if (tipo == 'mantenimiento') {
      final mantenimiento = evento['data'] as Mantenimiento;
      return _buildEventoMantenimiento(mantenimiento, fecha, isLast);
    } else {
      final reporte = evento['data'] as ReporteFalla;
      return _buildEventoReporte(reporte, fecha, isLast);
    }
  }

  Widget _buildEventoMantenimiento(Mantenimiento mantenimiento, DateTime fecha, bool isLast) {
    final esCompletado = mantenimiento.estado == 'completado';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Línea vertical
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: esCompletado ? Colors.green : Colors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Icon(
                esCompletado ? Icons.check : Icons.schedule,
                color: Colors.white,
                size: 20,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 80,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        
        // Card del evento
        Expanded(
          child: Card(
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
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'MANTENIMIENTO',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('dd/MM/yyyy').format(fecha),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    mantenimiento.descripcion,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Técnico: ${mantenimiento.tecnicoNombre}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  if (mantenimiento.duracion != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Duración: ${mantenimiento.duracion} min',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                  if (mantenimiento.costo != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Costo: \$${mantenimiento.costo!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEventoReporte(ReporteFalla reporte, DateTime fecha, bool isLast) {
    final prioridadColor = _getPrioridadColor(reporte.prioridad);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Línea vertical
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: prioridadColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.warning, color: Colors.white, size: 20),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 80,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        
        // Card del evento
        Expanded(
          child: Card(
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
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'REPORTE DE FALLA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: prioridadColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: prioridadColor),
                        ),
                        child: Text(
                          reporte.prioridad.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: prioridadColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('dd/MM/yyyy').format(fecha),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    reporte.titulo,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reporte.descripcion,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reportado por: ${reporte.reportadoPorNombre}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== TAB MANTENIMIENTOS ====================
  
  Widget _buildMantenimientos(BuildContext context, DataProvider dataProvider) {
    return StreamBuilder<List<Mantenimiento>>(
      stream: dataProvider.obtenerMantenimientosPorEquipo(equipo.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final mantenimientos = snapshot.data ?? [];

        if (mantenimientos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.build_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('No hay mantenimientos registrados', 
                     style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        // Calcular estadísticas
        final completados = mantenimientos.where((m) => m.estado == 'completado').length;
        final costoTotal = mantenimientos
            .where((m) => m.costo != null)
            .fold(0.0, (sum, m) => sum + m.costo!);

        return Column(
          children: [
            // Estadísticas
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  Expanded(
                    child: _buildEstadistica(
                      'Total',
                      mantenimientos.length.toString(),
                      Icons.list,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildEstadistica(
                      'Completados',
                      completados.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildEstadistica(
                      'Costo Total',
                      '\$${costoTotal.toStringAsFixed(0)}',
                      Icons.attach_money,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            
            // Lista
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: mantenimientos.length,
                itemBuilder: (context, index) {
                  final mantenimiento = mantenimientos[index];
                  return _buildMantenimientoCard(mantenimiento);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMantenimientoCard(Mantenimiento mantenimiento) {
    final estadoColor = mantenimiento.estado == 'completado' ? Colors.green : Colors.orange;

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
                  DateFormat('dd/MM/yyyy').format(
                    mantenimiento.fechaRealizada ?? mantenimiento.fechaProgramada,
                  ),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              mantenimiento.descripcion,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  mantenimiento.tecnicoNombre,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            if (mantenimiento.costo != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.attach_money, size: 16, color: Colors.green.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '\$${mantenimiento.costo!.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==================== TAB REPORTES ====================
  
  Widget _buildReportes(BuildContext context, DataProvider dataProvider) {
    return StreamBuilder<List<ReporteFalla>>(
      stream: dataProvider.obtenerReportesPorEquipo(equipo.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final reportes = snapshot.data ?? [];

        if (reportes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.report_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('No hay reportes de fallas', 
                     style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        // Calcular estadísticas
        final resueltos = reportes.where((r) => r.estado == 'resuelto').length;
        final criticos = reportes.where((r) => r.prioridad == 'critica' || r.prioridad == 'alta').length;

        return Column(
          children: [
            // Estadísticas
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  Expanded(
                    child: _buildEstadistica(
                      'Total',
                      reportes.length.toString(),
                      Icons.list,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildEstadistica(
                      'Resueltos',
                      resueltos.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildEstadistica(
                      'Críticos',
                      criticos.toString(),
                      Icons.warning,
                      Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            
            // Lista
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: reportes.length,
                itemBuilder: (context, index) {
                  final reporte = reportes[index];
                  return _buildReporteCard(reporte);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReporteCard(ReporteFalla reporte) {
    final prioridadColor = _getPrioridadColor(reporte.prioridad);
    final estadoColor = _getEstadoColorReporte(reporte.estado);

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
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              reporte.descripcion,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  reporte.reportadoPorNombre,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== WIDGETS AUXILIARES ====================
  
  Widget _buildEstadistica(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'activo':
        return Colors.green;
      case 'mantenimiento':
        return Colors.orange;
      case 'fuera_servicio':
        return Colors.red;
      default:
        return Colors.grey;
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

  Color _getEstadoColorReporte(String estado) {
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