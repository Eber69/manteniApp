import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notificacion_model.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  String? _fcmToken;
  int _unreadCount = 0;
  
  String? get fcmToken => _fcmToken;
  int get unreadCount => _unreadCount;

  // ==================== INICIALIZACIÓN ====================

  Future<void> initialize() async {
    try {
      // Solo inicializar notificaciones en plataformas nativas (no web)
      if (!kIsWeb) {
        // Configurar notificaciones locales
        const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosSettings = DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        
        const initSettings = InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        );
        
        await _localNotifications.initialize(
          initSettings,
          onDidReceiveNotificationResponse: _onNotificationTapped,
        );
        
        // Solicitar permisos
        NotificationSettings settings = await _messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        
        print('Permisos de notificación: ${settings.authorizationStatus}');
        
        // Intentar obtener el token FCM (puede fallar, pero no debe detener la app)
        try {
          _fcmToken = await _messaging.getToken();
          if (_fcmToken != null) {
            print('FCM Token: $_fcmToken');
          }
        } catch (e) {
          print('⚠️ No se pudo obtener FCM token (esto es normal en algunas configuraciones): $e');
          // No detener la app si falla
        }
        
        // Configurar listeners de mensajes
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
        
        // Verificar si la app se abrió desde una notificación
        RemoteMessage? initialMessage = await _messaging.getInitialMessage();
        if (initialMessage != null) {
          _handleMessageOpenedApp(initialMessage);
        }
      }
      
      print('✅ NotificationService inicializado correctamente');
    } catch (e) {
      print('⚠️ Error al inicializar NotificationService: $e');
      // No detener la app, continuar sin notificaciones push
    }
  }

  // ==================== HANDLERS DE MENSAJES ====================

  void _handleForegroundMessage(RemoteMessage message) {
    print('📨 Mensaje recibido en primer plano: ${message.notification?.title}');
    
    if (message.notification != null && !kIsWeb) {
      _showLocalNotification(
        title: message.notification!.title ?? 'Nueva notificación',
        body: message.notification!.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('👆 Notificación tocada: ${response.payload}');
    // Aquí puedes navegar a una pantalla específica si es necesario
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    print('🔓 App abierta desde notificación: ${message.notification?.title}');
    // Aquí puedes navegar a una pantalla específica si es necesario
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'manteniapp_channel',
        'ManteniApp Notifications',
        channelDescription: 'Notificaciones de mantenimiento y equipos',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
        payload: payload,
      );
    } catch (e) {
      print('Error al mostrar notificación local: $e');
    }
  }

  // ==================== CREAR NOTIFICACIONES EN FIRESTORE ====================

  Future<void> notificarMantenimientoProgramado({
    required String tecnicoId,
    required String equipoNombre,
    required DateTime fechaProgramada,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': tecnicoId,
        'tipo': 'mantenimiento_programado',
        'titulo': 'Nuevo Mantenimiento Asignado',
        'mensaje': 'Se te ha asignado un mantenimiento para $equipoNombre',
        'leida': false,
        'equipoId': null,
        'reporteId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: 'Nuevo Mantenimiento Asignado',
          body: 'Se te ha asignado un mantenimiento para $equipoNombre',
        );
      }
    } catch (e) {
      print('Error al crear notificación de mantenimiento programado: $e');
    }
  }

  Future<void> notificarMantenimientoCompletado({
    required String userId,
    required String equipoNombre,
    required String tecnicoNombre,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': userId,
        'tipo': 'mantenimiento_completado',
        'titulo': 'Mantenimiento Completado',
        'mensaje': '$tecnicoNombre completó el mantenimiento de $equipoNombre',
        'leida': false,
        'equipoId': null,
        'reporteId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: 'Mantenimiento Completado',
          body: '$tecnicoNombre completó el mantenimiento de $equipoNombre',
        );
      }
    } catch (e) {
      print('Error al crear notificación de mantenimiento completado: $e');
    }
  }

  Future<void> notificarReporteResuelto({
    required String userId,
    required String equipoNombre,
    required String reporteId,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': userId,
        'tipo': 'reporte_resuelto',
        'titulo': 'Reporte Resuelto',
        'mensaje': 'Tu reporte de $equipoNombre ha sido resuelto',
        'leida': false,
        'equipoId': null,
        'reporteId': reporteId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: 'Reporte Resuelto',
          body: 'Tu reporte de $equipoNombre ha sido resuelto',
        );
      }
    } catch (e) {
      print('Error al crear notificación de reporte resuelto: $e');
    }
  }

  Future<void> notificarReporteAsignado({
    required String tecnicoId,
    required String tecnicoNombre,
    required String equipoNombre,
    required String reporteId,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': tecnicoId,
        'tipo': 'reporte_asignado',
        'titulo': 'Nuevo Reporte Asignado',
        'mensaje': 'Se te ha asignado un reporte para $equipoNombre',
        'leida': false,
        'equipoId': null,
        'reporteId': reporteId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: 'Nuevo Reporte Asignado',
          body: 'Se te ha asignado un reporte para $equipoNombre',
        );
      }
    } catch (e) {
      print('Error al crear notificación de reporte asignado: $e');
    }
  }

  Future<void> notificarAdminReporteCritico({
    required String adminId,
    required String equipoNombre,
    required String reporteId,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': adminId,
        'tipo': 'reporte_critico',
        'titulo': '⚠️ Reporte Crítico',
        'mensaje': 'Nuevo reporte crítico para $equipoNombre',
        'leida': false,
        'equipoId': null,
        'reporteId': reporteId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: '⚠️ Reporte Crítico',
          body: 'Nuevo reporte crítico para $equipoNombre',
        );
      }
    } catch (e) {
      print('Error al crear notificación de reporte crítico: $e');
    }
  }

  // ✅ NUEVO MÉTODO: Notificar cuando se crea cualquier reporte
  Future<void> notificarNuevoReporte({
    required String adminId,
    required String equipoNombre,
    required String reporteId,
    required String prioridad,
  }) async {
    try {
      // Emoji según prioridad
      String emoji = '';
      if (prioridad == 'critica') {
        emoji = '🚨';
      } else if (prioridad == 'alta') {
        emoji = '⚠️';
      } else if (prioridad == 'media') {
        emoji = '🔶';
      } else {
        emoji = 'ℹ️';
      }
      
      await _firestore.collection('notificaciones').add({
        'userId': adminId,
        'tipo': 'nuevo_reporte',
        'titulo': '$emoji Nuevo Reporte',
        'mensaje': 'Nuevo reporte para $equipoNombre (Prioridad: $prioridad)',
        'leida': false,
        'equipoId': null,
        'reporteId': reporteId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: '$emoji Nuevo Reporte',
          body: 'Nuevo reporte para $equipoNombre',
        );
      }
    } catch (e) {
      print('Error al crear notificación de nuevo reporte: $e');
    }
  }

  Future<void> notificarEquipoNecesitaMantenimiento({
    required String userId,
    required String equipoNombre,
    required String equipoId,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'userId': userId,
        'tipo': 'mantenimiento_proximo',
        'titulo': 'Mantenimiento Próximo',
        'mensaje': '$equipoNombre necesita mantenimiento pronto',
        'leida': false,
        'equipoId': equipoId,
        'reporteId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      // Mostrar notificación local si la app está activa
      if (!kIsWeb) {
        await _showLocalNotification(
          title: 'Mantenimiento Próximo',
          body: '$equipoNombre necesita mantenimiento pronto',
        );
      }
    } catch (e) {
      print('Error al crear notificación de mantenimiento próximo: $e');
    }
  }

  // ==================== OBTENER NOTIFICACIONES ====================

  Stream<List<Notificacion>> obtenerNotificacionesStream(String userId) {
    return _firestore
        .collection('notificaciones')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final notificaciones = snapshot.docs
              .map((doc) => Notificacion.fromFirestore(doc))
              .toList();
          
          // Actualizar contador de no leídas
          _unreadCount = notificaciones.where((n) => !n.leida).length;
          notifyListeners();
          
          return notificaciones;
        });
  }

  Future<void> marcarComoLeida(String notificacionId) async {
    try {
      await _firestore
          .collection('notificaciones')
          .doc(notificacionId)
          .update({'leida': true});
    } catch (e) {
      print('Error al marcar notificación como leída: $e');
    }
  }

  Future<void> marcarTodasComoLeidas(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notificaciones')
          .where('userId', isEqualTo: userId)
          .where('leida', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'leida': true});
      }
      await batch.commit();
      
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      print('Error al marcar todas las notificaciones como leídas: $e');
    }
  }

  Future<void> eliminarNotificacion(String notificacionId) async {
    try {
      await _firestore
          .collection('notificaciones')
          .doc(notificacionId)
          .delete();
    } catch (e) {
      print('Error al eliminar notificación: $e');
    }
  }
}