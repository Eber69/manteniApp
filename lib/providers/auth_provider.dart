import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Usuario? _usuario;
  bool _isLoading = false;

  Usuario? get usuario => _usuario;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _usuario != null;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _usuario = null;
      notifyListeners();
      return;
    }

    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      
      if (userDoc.exists) {
        _usuario = Usuario.fromFirestore(userDoc);
      } else {
        _usuario = null;
      }
      notifyListeners();
    } catch (e) {
      print('Error al cargar usuario: $e');
      _usuario = null;
      notifyListeners();
    }
  }

  // ==================== LOGIN ====================
  
  Future<String?> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        await _auth.signOut();
        return 'Usuario no encontrado en la base de datos';
      }

      _usuario = Usuario.fromFirestore(userDoc);
      _isLoading = false;
      notifyListeners();
      return null; // Sin error

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      
      switch (e.code) {
        case 'user-not-found':
          return 'No existe una cuenta con este correo';
        case 'wrong-password':
          return 'Contraseña incorrecta';
        case 'invalid-email':
          return 'Correo electrónico inválido';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada';
        default:
          return 'Error al iniciar sesión: ${e.message}';
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Error inesperado: $e';
    }
  }

  // ==================== LOGOUT ====================
  
  Future<void> logout() async {
    try {
      await _auth.signOut();
      _usuario = null;
      notifyListeners();
    } catch (e) {
      print('Error al cerrar sesión: $e');
    }
  }

  // ==================== REGISTRO ====================
  
  Future<String?> registro(String email, String password, String nombre) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Crear usuario en Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Crear documento de usuario en Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': email,
        'nombre': nombre,
        'rol': 'usuario', // Por defecto es usuario común
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Cargar el usuario recién creado
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();
      
      _usuario = Usuario.fromFirestore(userDoc);
      _isLoading = false;
      notifyListeners();
      return null; // Sin error

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      
      switch (e.code) {
        case 'weak-password':
          return 'La contraseña es muy débil';
        case 'email-already-in-use':
          return 'Ya existe una cuenta con este correo';
        case 'invalid-email':
          return 'Correo electrónico inválido';
        default:
          return 'Error al registrar: ${e.message}';
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Error inesperado: $e';
    }
  }

  // ==================== REGISTRO DE USUARIO (SOLO ADMIN) ====================
  
  Future<void> registrarUsuario({
    required String email,
    required String password,
    required String nombre,
    required String rol,
  }) async {
    try {
      // Guardar el usuario actual (admin)
      final currentUser = _auth.currentUser;
      
      // Crear nuevo usuario en Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Guardar información adicional en Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': email,
        'nombre': nombre,
        'rol': rol,
        'createdAt': FieldValue.serverTimestamp(),
        'creadoPor': currentUser?.uid,
      });

      // Cerrar sesión del nuevo usuario para que no quede logueado
      await _auth.signOut();
      
      // Volver a iniciar sesión con el admin original si existe
      if (currentUser != null) {
        // El auth state listener se encargará de recargar el usuario
        // Por ahora simplemente notificamos
        notifyListeners();
      }
    } catch (e) {
      print('Error al registrar usuario: $e');
      rethrow;
    }
  }
}