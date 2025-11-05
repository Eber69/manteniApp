import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipo_model.dart';
import '../models/reporte_model.dart';
import '../models/mantenimiento_model.dart';
import '../models/usuario_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== EQUIPOS ==========
  
  // Crear equipo
  Future<String> crearEquipo(Equipo equipo) async {
    try {
      DocumentReference ref = await _firestore.collection('equipos').add(equipo.toMap());
      return ref.id;
    } catch (e) {
      print('Error al crear equipo: $e');
      rethrow;
    }
  }

  // Obtener todos los equipos
  Stream<List<Equipo>> obtenerEquipos() {
    return _firestore
        .collection('equipos')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Equipo.fromFirestore(doc)).toList());
  }

  // Obtener equipo por ID
  Future<Equipo?> obtenerEquipoPorId(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('equipos').doc(id).get();
      if (doc.exists) {
        return Equipo.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error al obtener equipo: $e');
      return null;
    }
  }

  // Actualizar equipo
  Future<void> actualizarEquipo(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('equipos').doc(id).update(data);
    } catch (e) {
      print('Error al actualizar equipo: $e');
      rethrow;
    }
  }

  // Eliminar equipo
  Future<void> eliminarEquipo(String id) async {
    try {
      await _firestore.collection('equipos').doc(id).delete();
    } catch (e) {
      print('Error al eliminar equipo: $e');
      rethrow;
    }
  }

  // ========== REPORTES DE FALLAS ==========
  
  // Crear reporte
  Future<String> crearReporte(ReporteFalla reporte) async {
    try {
      DocumentReference ref = await _firestore.collection('reportes_fallas').add(reporte.toMap());
      return ref.id;
    } catch (e) {
      print('Error al crear reporte: $e');
      rethrow;
    }
  }

  // Obtener todos los reportes
  Stream<List<ReporteFalla>> obtenerReportes() {
    return _firestore
        .collection('reportes_fallas')
        .orderBy('fechaReporte', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ReporteFalla.fromFirestore(doc)).toList());
  }

  // Obtener reportes de un usuario específico
  Stream<List<ReporteFalla>> obtenerReportesPorUsuario(String uid) {
    return _firestore
        .collection('reportes_fallas')
        .where('reportadoPor', isEqualTo: uid)
        .orderBy('fechaReporte', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ReporteFalla.fromFirestore(doc)).toList());
  }

  // Obtener reportes por equipo (NUEVO)
  Stream<List<ReporteFalla>> obtenerReportesPorEquipo(String equipoId) {
    return _firestore
        .collection('reportes_fallas')
        .where('equipoId', isEqualTo: equipoId)
        .snapshots()
        .map((snapshot) {
          final reportes = snapshot.docs
              .map((doc) => ReporteFalla.fromFirestore(doc))
              .toList();
          
          // Ordenar por fecha (más reciente primero)
          reportes.sort((a, b) => b.fechaReporte.compareTo(a.fechaReporte));
          
          return reportes;
        });
  }

  // Actualizar reporte
  Future<void> actualizarReporte(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('reportes_fallas').doc(id).update(data);
    } catch (e) {
      print('Error al actualizar reporte: $e');
      rethrow;
    }
  }

  // ========== MANTENIMIENTOS ==========
  
  // Crear mantenimiento
  Future<String> crearMantenimiento(Mantenimiento mantenimiento) async {
    try {
      DocumentReference ref = await _firestore.collection('mantenimientos').add(mantenimiento.toMap());
      
      // Actualizar fecha de próximo mantenimiento en el equipo
      if (mantenimiento.proximoMantenimiento != null) {
        await actualizarEquipo(mantenimiento.equipoId, {
          'ultimoMantenimiento': Timestamp.fromDate(mantenimiento.fechaRealizada ?? DateTime.now()),
          'proximoMantenimiento': Timestamp.fromDate(mantenimiento.proximoMantenimiento!),
        });
      }
      
      return ref.id;
    } catch (e) {
      print('Error al crear mantenimiento: $e');
      rethrow;
    }
  }

  // Obtener mantenimientos de un equipo (ACTUALIZADO)
  Stream<List<Mantenimiento>> obtenerMantenimientosPorEquipo(String equipoId) {
    return _firestore
        .collection('mantenimientos')
        .where('equipoId', isEqualTo: equipoId)
        .snapshots()
        .map((snapshot) {
          final mantenimientos = snapshot.docs
              .map((doc) => Mantenimiento.fromFirestore(doc))
              .toList();
          
          // Ordenar por fecha (más reciente primero)
          mantenimientos.sort((a, b) {
            final fechaA = a.fechaRealizada ?? a.fechaProgramada;
            final fechaB = b.fechaRealizada ?? b.fechaProgramada;
            return fechaB.compareTo(fechaA);
          });
          
          return mantenimientos;
        });
  }

  // Obtener todos los mantenimientos (bitácora)
  Stream<List<Mantenimiento>> obtenerTodosMantenimientos() {
    return _firestore
        .collection('mantenimientos')
        .snapshots()
        .map((snapshot) {
          final mantenimientos = snapshot.docs
              .map((doc) => Mantenimiento.fromFirestore(doc))
              .toList();
          
          // Ordenar en memoria
          mantenimientos.sort((a, b) => b.fechaProgramada.compareTo(a.fechaProgramada));
          
          return mantenimientos;
        });
  }

  // Obtener mantenimientos de un técnico
  Stream<List<Mantenimiento>> obtenerMantenimientosPorTecnico(String tecnicoId) {
    return _firestore
        .collection('mantenimientos')
        .where('tecnicoId', isEqualTo: tecnicoId)
        .snapshots()
        .map((snapshot) {
          final mantenimientos = snapshot.docs
              .map((doc) => Mantenimiento.fromFirestore(doc))
              .toList();
          
          // Ordenar en memoria
          mantenimientos.sort((a, b) => b.fechaProgramada.compareTo(a.fechaProgramada));
          
          return mantenimientos;
        });
  }

  // Actualizar mantenimiento
  Future<void> actualizarMantenimiento(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('mantenimientos').doc(id).update(data);
    } catch (e) {
      print('Error al actualizar mantenimiento: $e');
      rethrow;
    }
  }

  // ========== USUARIOS ==========
  
  // Obtener todos los usuarios
  Stream<List<Usuario>> obtenerUsuarios() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Usuario.fromFirestore(doc))
            .toList());
  }

  // Actualizar rol de usuario
  Future<void> actualizarRolUsuario(String uid, String nuevoRol) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'rol': nuevoRol,
      });
    } catch (e) {
      print('Error al actualizar rol: $e');
      rethrow;
    }
  }

  // Eliminar usuario
  Future<void> eliminarUsuario(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
    } catch (e) {
      print('Error al eliminar usuario: $e');
      rethrow;
    }
  }

  // ========== NOTIFICACIONES ==========
  
  // Crear notificación
  Future<void> crearNotificacion({
    required String userId,
    required String tipo,
    required String titulo,
    required String mensaje,
    String? equipoId,
    String? reporteId,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': userId,
        'tipo': tipo,
        'titulo': titulo,
        'mensaje': mensaje,
        'leida': false,
        'equipoId': equipoId,
        'reporteId': reporteId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error al crear notificación: $e');
    }
  }

  // Obtener notificaciones de un usuario
  Stream<QuerySnapshot> obtenerNotificaciones(String userId) {
    return _firestore
        .collection('notificaciones')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  // Marcar notificación como leída
  Future<void> marcarNotificacionLeida(String notifId) async {
    try {
      await _firestore.collection('notificaciones').doc(notifId).update({'leida': true});
    } catch (e) {
      print('Error al marcar notificación: $e');
    }
  }
}