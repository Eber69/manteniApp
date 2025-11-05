import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../models/reporte_model.dart';
import '../models/mantenimiento_model.dart';
import '../models/usuario_model.dart';
import '../services/firestore_service.dart';

class DataProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ==================== EQUIPOS ====================
  
  Stream<List<Equipo>> obtenerEquipos() {
    return _firestoreService.obtenerEquipos();
  }

  Future<Equipo?> obtenerEquipoPorId(String id) {
    return _firestoreService.obtenerEquipoPorId(id);
  }

  Future<String> crearEquipo(Equipo equipo) async {
    String id = await _firestoreService.crearEquipo(equipo);
    notifyListeners();
    return id;
  }

  Future<void> actualizarEquipo(String id, Map<String, dynamic> data) async {
    await _firestoreService.actualizarEquipo(id, data);
    notifyListeners();
  }

  Future<void> eliminarEquipo(String id) async {
    await _firestoreService.eliminarEquipo(id);
    notifyListeners();
  }

  // ==================== REPORTES ====================
  
  Stream<List<ReporteFalla>> obtenerReportes() {
    return _firestoreService.obtenerReportes();
  }

  Stream<List<ReporteFalla>> obtenerReportesPorUsuario(String uid) {
    return _firestoreService.obtenerReportesPorUsuario(uid);
  }

  // Obtener reportes por equipo (NUEVO)
  Stream<List<ReporteFalla>> obtenerReportesPorEquipo(String equipoId) {
    return _firestoreService.obtenerReportesPorEquipo(equipoId);
  }

  Future<String> crearReporte(ReporteFalla reporte) async {
    String id = await _firestoreService.crearReporte(reporte);
    notifyListeners();
    return id;
  }

  Future<void> actualizarReporte(String id, Map<String, dynamic> data) async {
    await _firestoreService.actualizarReporte(id, data);
    notifyListeners();
  }

  // ==================== MANTENIMIENTOS ====================
  
  // Obtener mantenimientos por equipo (NUEVO)
  Stream<List<Mantenimiento>> obtenerMantenimientosPorEquipo(String equipoId) {
    return _firestoreService.obtenerMantenimientosPorEquipo(equipoId);
  }

  // Alias para compatibilidad
  Stream<List<Mantenimiento>> obtenerMantenimientos() {
    return _firestoreService.obtenerTodosMantenimientos();
  }

  Stream<List<Mantenimiento>> obtenerTodosMantenimientos() {
    return _firestoreService.obtenerTodosMantenimientos();
  }

  Stream<List<Mantenimiento>> obtenerMantenimientosPorTecnico(String tecnicoId) {
    return _firestoreService.obtenerMantenimientosPorTecnico(tecnicoId);
  }

  Future<String> crearMantenimiento(Mantenimiento mantenimiento) async {
    String id = await _firestoreService.crearMantenimiento(mantenimiento);
    notifyListeners();
    return id;
  }

  Future<void> actualizarMantenimiento(String id, Map<String, dynamic> data) async {
    await _firestoreService.actualizarMantenimiento(id, data);
    notifyListeners();
  }

  // ==================== USUARIOS ====================
  
  Stream<List<Usuario>> obtenerUsuarios() {
    return _firestoreService.obtenerUsuarios();
  }

  Future<void> actualizarRolUsuario(String uid, String nuevoRol) async {
    await _firestoreService.actualizarRolUsuario(uid, nuevoRol);
    notifyListeners();
  }

  Future<void> eliminarUsuario(String uid) async {
    await _firestoreService.eliminarUsuario(uid);
    notifyListeners();
  }
}