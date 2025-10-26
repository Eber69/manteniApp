import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream del usuario actual
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Obtener usuario actual
  User? get currentUser => _auth.currentUser;

  // Registrar usuario común (auto-registro)
  Future<Usuario?> registrarUsuarioComun({
    required String email,
    required String password,
    required String nombre,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      Usuario nuevoUsuario = Usuario(
        uid: result.user!.uid,
        email: email,
        nombre: nombre,
        rol: 'usuario',
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(result.user!.uid).set(nuevoUsuario.toMap());

      return nuevoUsuario;
    } catch (e) {
      print('Error en registro: $e');
      rethrow;
    }
  }

  // Crear técnico o admin (solo por admin)
  Future<Usuario?> crearUsuarioAdmin({
    required String email,
    required String password,
    required String nombre,
    required String rol, // 'tecnico' o 'admin'
    required String adminUid,
  }) async {
    try {
      // Verificar que quien crea es admin
      DocumentSnapshot adminDoc = await _firestore.collection('users').doc(adminUid).get();
      if ((adminDoc.data() as Map)['rol'] != 'admin') {
        throw Exception('Solo los administradores pueden crear técnicos o admins');
      }

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      Usuario nuevoUsuario = Usuario(
        uid: result.user!.uid,
        email: email,
        nombre: nombre,
        rol: rol,
        createdAt: DateTime.now(),
        creadoPor: adminUid,
      );

      await _firestore.collection('users').doc(result.user!.uid).set(nuevoUsuario.toMap());

      // Cerrar sesión del usuario recién creado y volver al admin
      await _auth.signOut();

      return nuevoUsuario;
    } catch (e) {
      print('Error al crear usuario: $e');
      rethrow;
    }
  }

  // Login
  Future<Usuario?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return await obtenerUsuario(result.user!.uid);
    } catch (e) {
      print('Error en login: $e');
      rethrow;
    }
  }

  // Obtener datos del usuario
  Future<Usuario?> obtenerUsuario(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return Usuario.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error al obtener usuario: $e');
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}