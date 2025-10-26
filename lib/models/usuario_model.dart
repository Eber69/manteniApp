import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  final String email;
  final String nombre;
  final String rol; // 'admin', 'tecnico', 'usuario'
  final DateTime createdAt;
  final String? creadoPor;

  Usuario({
    required this.uid,
    required this.email,
    required this.nombre,
    required this.rol,
    required this.createdAt,
    this.creadoPor,
  });

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Usuario(
      uid: doc.id,
      email: data['email'] ?? '',
      nombre: data['nombre'] ?? '',
      rol: data['rol'] ?? 'usuario',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      creadoPor: data['creadoPor'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nombre': nombre,
      'rol': rol,
      'createdAt': Timestamp.fromDate(createdAt),
      'creadoPor': creadoPor,
    };
  }
}