import 'package:cloud_firestore/cloud_firestore.dart';

class Notificacion {
  final String id;
  final String userId;
  final String tipo; // 'mantenimiento_proximo', 'reporte_asignado', 'reporte_resuelto'
  final String titulo;
  final String mensaje;
  final bool leida;
  final String? equipoId;
  final String? reporteId;
  final DateTime createdAt;

  Notificacion({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    this.equipoId,
    this.reporteId,
    required this.createdAt,
  });

  factory Notificacion.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Notificacion(
      id: doc.id,
      userId: data['userId'] ?? '',
      tipo: data['tipo'] ?? '',
      titulo: data['titulo'] ?? '',
      mensaje: data['mensaje'] ?? '',
      leida: data['leida'] ?? false,
      equipoId: data['equipoId'],
      reporteId: data['reporteId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tipo': tipo,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': leida,
      'equipoId': equipoId,
      'reporteId': reporteId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}