import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/reporte_model.dart';

class VerReportesScreen extends StatelessWidget {
  const VerReportesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes de Fallas'),
      ),
      body: StreamBuilder<List<ReporteFalla>>(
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
                  Text('No hay reportes de fallas', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final reporte = reportes[index];
              return _buildReporteCard(context, reporte, authProvider);
            },
          );
        },
      ),
    );
  }

  Widget _buildReporteCard(BuildContext context, ReporteFalla reporte, AuthProvider authProvider) {
    Color prioridadColor;
    Color estadoColor;

    // Color según prioridad
    switch (reporte.prioridad) {
      case 'baja':
        prioridadColor = Colors.green;
        break;
      case 'media':
        prioridadColor = Colors.orange;
        break;
      case 'alta':
        prioridadColor = Colors.red;
        break;
      case 'critica':
        prioridadColor = Colors.purple;
        break;
      default:
        prioridadColor = Colors.grey;
    }

    // Color según estado
    switch (reporte.estado) {
      case 'pendiente':
        estadoColor = Colors.orange;
        break;
      case 'en_proceso':
        estadoColor = Colors.blue;
        break;
      case 'resuelto':
        estadoColor = Colors.green;
        break;
      default:
        estadoColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarDetalleReporte(context, reporte, authProvider),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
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
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: prioridadColor,
                      ),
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
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: estadoColor,
                      ),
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
              
              // Título
              Text(
                reporte.titulo,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              
              // Equipo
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
              
              // Reportado por
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Reportado por: ${reporte.reportadoPorNombre}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              
              // Asignado a (si existe)
              if (reporte.asignadoA != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.engineering, size: 16, color: Colors.blue.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Asignado',
                      style: TextStyle(fontSize: 12, color: Colors.blue.shade600),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDetalleReporte(BuildContext context, ReporteFalla reporte, AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                // Título
                Text(
                  reporte.titulo,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                // Badges
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(reporte.prioridad.toUpperCase()),
                      backgroundColor: _getPrioridadColor(reporte.prioridad).withOpacity(0.2),
                    ),
                    Chip(
                      label: Text(reporte.estado.replaceAll('_', ' ').toUpperCase()),
                      backgroundColor: _getEstadoColor(reporte.estado).withOpacity(0.2),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Descripción
                _buildSeccion('Descripción', reporte.descripcion),
                const SizedBox(height: 16),
                
                // Equipo
                _buildSeccion('Equipo', reporte.equipoNombre),
                const SizedBox(height: 16),
                
                // Reportado por
                _buildSeccion('Reportado por', reporte.reportadoPorNombre),
                const SizedBox(height: 16),
                
                // Fecha
                _buildSeccion(
                  'Fecha de reporte',
                  DateFormat('dd/MM/yyyy HH:mm').format(reporte.fechaReporte),
                ),
                const SizedBox(height: 16),
                
                // Fotos (si hay)
                if (reporte.fotosUrls.isNotEmpty) ...[
                  const Text(
                    'Fotos adjuntas:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: reporte.fotosUrls.length,
                      itemBuilder: (context, index) {
                        return Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: NetworkImage(reporte.fotosUrls[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Botones de acción
                if (authProvider.usuario?.rol == 'admin' || authProvider.usuario?.rol == 'tecnico')
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _mostrarCambiarEstado(context, reporte);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Cambiar Estado'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSeccion(String titulo, String contenido) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          contenido,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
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

  void _mostrarCambiarEstado(BuildContext context, ReporteFalla reporte) {
    String nuevoEstado = reporte.estado;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Estado'),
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
              final dataProvider = Provider.of<DataProvider>(context, listen: false);
              try {
                await dataProvider.actualizarReporte(reporte.id, {
                  'estado': nuevoEstado,
                  if (nuevoEstado == 'resuelto') 'fechaResolucion': DateTime.now(),
                });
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
}