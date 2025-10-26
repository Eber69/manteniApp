import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';
import '../../models/mantenimiento_model.dart';
import 'crear_mantenimiento_screen.dart';

class VerMantenimientosScreen extends StatelessWidget {
  const VerMantenimientosScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mantenimientos'),
      ),
      body: StreamBuilder<List<Mantenimiento>>(
        stream: dataProvider.obtenerMantenimientos(),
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
                  Text('No hay mantenimientos registrados', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Los mantenimientos aparecerán aquí', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          // Separar por estado
          final programados = mantenimientos.where((m) => m.estado == 'programado').toList();
          final completados = mantenimientos.where((m) => m.estado == 'completado').toList();
          final cancelados = mantenimientos.where((m) => m.estado == 'cancelado').toList();

          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  labelColor: Colors.blue.shade700,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: 'Programados (${programados.length})'),
                    Tab(text: 'Completados (${completados.length})'),
                    Tab(text: 'Cancelados (${cancelados.length})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildListaMantenimientos(context, programados, dataProvider),
                      _buildListaMantenimientos(context, completados, dataProvider),
                      _buildListaMantenimientos(context, cancelados, dataProvider),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CrearMantenimientoScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Mantenimiento'),
      ),
    );
  }

  Widget _buildListaMantenimientos(BuildContext context, List<Mantenimiento> mantenimientos, DataProvider dataProvider) {
    if (mantenimientos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No hay mantenimientos en esta categoría', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: mantenimientos.length,
      itemBuilder: (context, index) {
        final mantenimiento = mantenimientos[index];
        return _buildMantenimientoCard(context, mantenimiento, dataProvider);
      },
    );
  }

  Widget _buildMantenimientoCard(BuildContext context, Mantenimiento mantenimiento, DataProvider dataProvider) {
    Color estadoColor;
    Color tipoColor;

    // Color según estado
    switch (mantenimiento.estado) {
      case 'programado':
        estadoColor = Colors.orange;
        break;
      case 'completado':
        estadoColor = Colors.green;
        break;
      case 'cancelado':
        estadoColor = Colors.red;
        break;
      default:
        estadoColor = Colors.grey;
    }

    // Color según tipo
    switch (mantenimiento.tipo) {
      case 'preventivo':
        tipoColor = Colors.blue;
        break;
      case 'correctivo':
        tipoColor = Colors.orange;
        break;
      default:
        tipoColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarDetalleMantenimiento(context, mantenimiento, dataProvider),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con badges
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: tipoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tipoColor),
                    ),
                    child: Text(
                      mantenimiento.tipo.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: tipoColor,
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
                      mantenimiento.estado.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: estadoColor,
                      ),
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

              // Equipo
              Row(
                children: [
                  Icon(Icons.build_circle, size: 20, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      mantenimiento.equipoNombre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Descripción
              Text(
                mantenimiento.descripcion,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Técnico
              Row(
                children: [
                  Icon(Icons.engineering, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Técnico: ${mantenimiento.tecnicoNombre}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),

              // Duración (si está completado)
              if (mantenimiento.duracion != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.timer, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Duración: ${mantenimiento.duracion} min',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ],

              // Costo (si existe)
              if (mantenimiento.costo != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.attach_money, size: 16, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Costo: \$${mantenimiento.costo!.toStringAsFixed(2)}',
                      style: TextStyle(fontSize: 12, color: Colors.green.shade600, fontWeight: FontWeight.bold),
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

  void _mostrarDetalleMantenimiento(BuildContext context, Mantenimiento mantenimiento, DataProvider dataProvider) {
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
                  mantenimiento.equipoNombre,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Badges
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(mantenimiento.tipo.toUpperCase()),
                      backgroundColor: mantenimiento.tipo == 'preventivo'
                          ? Colors.blue.withOpacity(0.2)
                          : Colors.orange.withOpacity(0.2),
                    ),
                    Chip(
                      label: Text(mantenimiento.estado.toUpperCase()),
                      backgroundColor: _getEstadoColor(mantenimiento.estado).withOpacity(0.2),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Información
                _buildSeccion('Descripción', mantenimiento.descripcion),
                const SizedBox(height: 16),

                _buildSeccion('Técnico', mantenimiento.tecnicoNombre),
                const SizedBox(height: 16),

                _buildSeccion(
                  'Fecha Programada',
                  DateFormat('dd/MM/yyyy HH:mm').format(mantenimiento.fechaProgramada),
                ),
                const SizedBox(height: 16),

                if (mantenimiento.fechaRealizada != null) ...[
                  _buildSeccion(
                    'Fecha Realizada',
                    DateFormat('dd/MM/yyyy HH:mm').format(mantenimiento.fechaRealizada!),
                  ),
                  const SizedBox(height: 16),
                ],

                if (mantenimiento.duracion != null) ...[
                  _buildSeccion('Duración', '${mantenimiento.duracion} minutos'),
                  const SizedBox(height: 16),
                ],

                if (mantenimiento.repuestos.isNotEmpty) ...[
                  const Text(
                    'Repuestos:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  ...mantenimiento.repuestos.map((repuesto) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, size: 16, color: Colors.green),
                            const SizedBox(width: 8),
                            Text(repuesto),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                ],

                if (mantenimiento.costo != null) ...[
                  _buildSeccion('Costo', '\$${mantenimiento.costo!.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                ],

                if (mantenimiento.observaciones != null) ...[
                  _buildSeccion('Observaciones', mantenimiento.observaciones!),
                  const SizedBox(height: 16),
                ],

                if (mantenimiento.proximoMantenimiento != null) ...[
                  _buildSeccion(
                    'Próximo Mantenimiento',
                    DateFormat('dd/MM/yyyy').format(mantenimiento.proximoMantenimiento!),
                  ),
                ],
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

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'programado':
        return Colors.orange;
      case 'completado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}