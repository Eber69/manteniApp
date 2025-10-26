import 'package:cloud_firestore/cloud_firestore.dart';

class Mantenimiento {
  final String id;
  final String equipoId;
  final String equipoNombre;
  final String tipo; // 'preventivo', 'correctivo'
  final String descripcion;
  final String tecnicoId;
  final String tecnicoNombre;
  final DateTime fechaProgramada;
  final DateTime? fechaRealizada;
  final int? duracion; // en minutos
  final List<String> repuestos;
  final double? costo;
  final String? observaciones;
  final List<String> fotosUrls;
  final DateTime? proximoMantenimiento;
  final String estado; // 'programado', 'completado', 'cancelado'

  Mantenimiento({
    required this.id,
    required this.equipoId,
    required this.equipoNombre,
    required this.tipo,
    required this.descripcion,
    required this.tecnicoId,
    required this.tecnicoNombre,
    required this.fechaProgramada,
    this.fechaRealizada,
    this.duracion,
    required this.repuestos,
    this.costo,
    this.observaciones,
    required this.fotosUrls,
    this.proximoMantenimiento,
    required this.estado,
  });

  factory Mantenimiento.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Mantenimiento(
      id: doc.id,
      equipoId: data['equipoId'] ?? '',
      equipoNombre: data['equipoNombre'] ?? '',
      tipo: data['tipo'] ?? 'preventivo',
      descripcion: data['descripcion'] ?? '',
      tecnicoId: data['tecnicoId'] ?? '',
      tecnicoNombre: data['tecnicoNombre'] ?? '',
      fechaProgramada: (data['fechaProgramada'] as Timestamp).toDate(),
      fechaRealizada: data['fechaRealizada'] != null
          ? (data['fechaRealizada'] as Timestamp).toDate()
          : null,
      duracion: data['duracion'],
      repuestos: List<String>.from(data['repuestos'] ?? []),
      costo: data['costo']?.toDouble(),
      observaciones: data['observaciones'],
      fotosUrls: List<String>.from(data['fotosUrls'] ?? []),
      proximoMantenimiento: data['proximoMantenimiento'] != null
          ? (data['proximoMantenimiento'] as Timestamp).toDate()
          : null,
      estado: data['estado'] ?? 'programado',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'equipoId': equipoId,
      'equipoNombre': equipoNombre,
      'tipo': tipo,
      'descripcion': descripcion,
      'tecnicoId': tecnicoId,
      'tecnicoNombre': tecnicoNombre,
      'fechaProgramada': Timestamp.fromDate(fechaProgramada),
      'fechaRealizada': fechaRealizada != null
          ? Timestamp.fromDate(fechaRealizada!)
          : null,
      'duracion': duracion,
      'repuestos': repuestos,
      'costo': costo,
      'observaciones': observaciones,
      'fotosUrls': fotosUrls,
      'proximoMantenimiento': proximoMantenimiento != null
          ? Timestamp.fromDate(proximoMantenimiento!)
          : null,
      'estado': estado,
    };
  }
}
