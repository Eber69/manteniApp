import 'package:cloud_firestore/cloud_firestore.dart';

class ReporteFalla {
  final String id;
  final String equipoId;
  final String equipoNombre;
  final String titulo;
  final String descripcion;
  final String prioridad; // 'baja', 'media', 'alta', 'critica'
  final String estado; // 'pendiente', 'en_proceso', 'resuelto'
  final List<String> fotosUrls;
  final String reportadoPor;
  final String reportadoPorNombre;
  final String? asignadoA;
  final DateTime fechaReporte;
  final DateTime? fechaResolucion;
  final String? observaciones;

  ReporteFalla({
    required this.id,
    required this.equipoId,
    required this.equipoNombre,
    required this.titulo,
    required this.descripcion,
    required this.prioridad,
    required this.estado,
    required this.fotosUrls,
    required this.reportadoPor,
    required this.reportadoPorNombre,
    this.asignadoA,
    required this.fechaReporte,
    this.fechaResolucion,
    this.observaciones,
  });

  factory ReporteFalla.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ReporteFalla(
      id: doc.id,
      equipoId: data['equipoId'] ?? '',
      equipoNombre: data['equipoNombre'] ?? '',
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      prioridad: data['prioridad'] ?? 'media',
      estado: data['estado'] ?? 'pendiente',
      fotosUrls: List<String>.from(data['fotosUrls'] ?? []),
      reportadoPor: data['reportadoPor'] ?? '',
      reportadoPorNombre: data['reportadoPorNombre'] ?? '',
      asignadoA: data['asignadoA'],
      fechaReporte: (data['fechaReporte'] as Timestamp).toDate(),
      fechaResolucion: data['fechaResolucion'] != null
          ? (data['fechaResolucion'] as Timestamp).toDate()
          : null,
      observaciones: data['observaciones'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'equipoId': equipoId,
      'equipoNombre': equipoNombre,
      'titulo': titulo,
      'descripcion': descripcion,
      'prioridad': prioridad,
      'estado': estado,
      'fotosUrls': fotosUrls,
      'reportadoPor': reportadoPor,
      'reportadoPorNombre': reportadoPorNombre,
      'asignadoA': asignadoA,
      'fechaReporte': Timestamp.fromDate(fechaReporte),
      'fechaResolucion': fechaResolucion != null
          ? Timestamp.fromDate(fechaResolucion!)
          : null,
      'observaciones': observaciones,
    };
  }
}