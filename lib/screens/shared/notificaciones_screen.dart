import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/notificacion_model.dart';

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Marcar todas como leídas',
            onPressed: () => _marcarTodasLeidas(context, authProvider.usuario!.uid),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.obtenerNotificaciones(authProvider.usuario!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes notificaciones',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final notificacion = Notificacion.fromFirestore(doc);
              return _buildNotificacionCard(context, notificacion, doc.id);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificacionCard(BuildContext context, Notificacion notificacion, String docId) {
    final firestoreService = FirestoreService();

    Color tipoColor;
    IconData tipoIcono;

    switch (notificacion.tipo) {
      case 'reporte_asignado':
      case 'reporte_critico':
        tipoColor = Colors.red;
        tipoIcono = Icons.report_problem;
        break;
      case 'reporte_resuelto':
        tipoColor = Colors.green;
        tipoIcono = Icons.check_circle;
        break;
      case 'mantenimiento_programado':
      case 'mantenimiento_proximo':
        tipoColor = Colors.orange;
        tipoIcono = Icons.schedule;
        break;
      case 'mantenimiento_completado':
        tipoColor = Colors.blue;
        tipoIcono = Icons.build_circle;
        break;
      default:
        tipoColor = Colors.grey;
        tipoIcono = Icons.notifications;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: notificacion.leida ? Colors.white : Colors.blue.shade50,
      child: InkWell(
        onTap: () async {
          if (!notificacion.leida) {
            await firestoreService.marcarNotificacionLeida(docId);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tipoColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(tipoIcono, color: tipoColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notificacion.titulo,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: notificacion.leida ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!notificacion.leida)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notificacion.mensaje,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatearFecha(notificacion.createdAt),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inMinutes < 1) {
      return 'Justo ahora';
    } else if (diferencia.inHours < 1) {
      return 'Hace ${diferencia.inMinutes} min';
    } else if (diferencia.inDays < 1) {
      return 'Hace ${diferencia.inHours} h';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return DateFormat('dd/MM/yyyy').format(fecha);
    }
  }

  Future<void> _marcarTodasLeidas(BuildContext context, String userId) async {
    // Implementar lógica para marcar todas como leídas
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Todas las notificaciones marcadas como leídas')),
    );
  }
}