import 'package:cloud_firestore/cloud_firestore.dart';

class Equipo {
  final String id;
  final String nombre;
  final String tipo;
  final String marca;
  final String modelo;
  final String numeroSerie;
  final DateTime fechaAdquisicion;
  final String ubicacion;
  final String estado; // 'activo', 'mantenimiento', 'fuera_servicio'
  final DateTime? ultimoMantenimiento;
  final DateTime? proximoMantenimiento;
  final int diasAlertaMantenimiento;
  final String? imagenUrl;
  final String createdBy;
  final DateTime createdAt;

  Equipo({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.marca,
    required this.modelo,
    required this.numeroSerie,
    required this.fechaAdquisicion,
    required this.ubicacion,
    required this.estado,
    this.ultimoMantenimiento,
    this.proximoMantenimiento,
    this.diasAlertaMantenimiento = 7,
    this.imagenUrl,
    required this.createdBy,
    required this.createdAt,
  });

  factory Equipo.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Equipo(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      tipo: data['tipo'] ?? '',
      marca: data['marca'] ?? '',
      modelo: data['modelo'] ?? '',
      numeroSerie: data['numeroSerie'] ?? '',
      fechaAdquisicion: (data['fechaAdquisicion'] as Timestamp).toDate(),
      ubicacion: data['ubicacion'] ?? '',
      estado: data['estado'] ?? 'activo',
      ultimoMantenimiento: data['ultimoMantenimiento'] != null
          ? (data['ultimoMantenimiento'] as Timestamp).toDate()
          : null,
      proximoMantenimiento: data['proximoMantenimiento'] != null
          ? (data['proximoMantenimiento'] as Timestamp).toDate()
          : null,
      diasAlertaMantenimiento: data['diasAlertaMantenimiento'] ?? 7,
      imagenUrl: data['imagenUrl'],
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'tipo': tipo,
      'marca': marca,
      'modelo': modelo,
      'numeroSerie': numeroSerie,
      'fechaAdquisicion': Timestamp.fromDate(fechaAdquisicion),
      'ubicacion': ubicacion,
      'estado': estado,
      'ultimoMantenimiento': ultimoMantenimiento != null
          ? Timestamp.fromDate(ultimoMantenimiento!)
          : null,
      'proximoMantenimiento': proximoMantenimiento != null
          ? Timestamp.fromDate(proximoMantenimiento!)
          : null,
      'diasAlertaMantenimiento': diasAlertaMantenimiento,
      'imagenUrl': imagenUrl,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get necesitaMantenimiento {
    if (proximoMantenimiento == null) return false;
    final diasRestantes = proximoMantenimiento!.difference(DateTime.now()).inDays;
    return diasRestantes <= diasAlertaMantenimiento;
  }
}