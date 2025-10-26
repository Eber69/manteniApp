import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Seleccionar imagen desde galería o cámara (retorna File en móvil)
  Future<File?> seleccionarImagen({bool fromCamera = false}) async {
    if (kIsWeb) {
      // En web no se puede usar File, usar seleccionarImagenBytes en su lugar
      return null;
    }
    
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error al seleccionar imagen: $e');
      return null;
    }
  }

  // Seleccionar imagen como bytes (funciona en web y móvil)
  Future<Uint8List?> seleccionarImagenBytes({bool fromCamera = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return await image.readAsBytes();
      }
      return null;
    } catch (e) {
      print('Error al seleccionar imagen: $e');
      return null;
    }
  }

  // Seleccionar múltiples imágenes
  Future<List<File>> seleccionarMultiplesImagenes() async {
    if (kIsWeb) {
      // En web no se puede usar File
      return [];
    }
    
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      return images.map((xFile) => File(xFile.path)).toList();
    } catch (e) {
      print('Error al seleccionar imágenes: $e');
      return [];
    }
  }

  // Seleccionar múltiples imágenes como bytes (funciona en web)
  Future<List<Uint8List>> seleccionarMultiplesImagenesBytes() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      List<Uint8List> bytesLista = [];
      for (var xFile in images) {
        bytesLista.add(await xFile.readAsBytes());
      }
      return bytesLista;
    } catch (e) {
      print('Error al seleccionar imágenes: $e');
      return [];
    }
  }

  // Subir imagen de equipo (acepta File o Uint8List)
  Future<String?> subirImagenEquipo(dynamic imagen, String equipoId) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('equipos/$equipoId/$fileName');
      
      UploadTask uploadTask;
      
      if (imagen is File) {
        // Móvil/Desktop
        uploadTask = ref.putFile(imagen);
      } else if (imagen is Uint8List) {
        // Web
        uploadTask = ref.putData(
          imagen,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        throw Exception('Tipo de imagen no soportado');
      }
      
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error al subir imagen de equipo: $e');
      return null;
    }
  }

  // Subir imagen de reporte (acepta File o Uint8List)
  Future<String?> subirImagenReporte(dynamic imagen, String reporteId) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('reportes/$reporteId/$fileName');
      
      UploadTask uploadTask;
      
      if (imagen is File) {
        uploadTask = ref.putFile(imagen);
      } else if (imagen is Uint8List) {
        uploadTask = ref.putData(
          imagen,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        throw Exception('Tipo de imagen no soportado');
      }
      
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error al subir imagen de reporte: $e');
      return null;
    }
  }

  // Subir múltiples imágenes de reporte (acepta File o Uint8List)
  Future<List<String>> subirImagenesReporte(List<dynamic> imagenes, String reporteId) async {
    List<String> urls = [];
    
    for (var imagen in imagenes) {
      String? url = await subirImagenReporte(imagen, reporteId);
      if (url != null) {
        urls.add(url);
      }
    }
    
    return urls;
  }

  // Subir imagen de mantenimiento (acepta File o Uint8List)
  Future<String?> subirImagenMantenimiento(dynamic imagen, String mantenimientoId) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('mantenimientos/$mantenimientoId/$fileName');
      
      UploadTask uploadTask;
      
      if (imagen is File) {
        uploadTask = ref.putFile(imagen);
      } else if (imagen is Uint8List) {
        uploadTask = ref.putData(
          imagen,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        throw Exception('Tipo de imagen no soportado');
      }
      
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error al subir imagen de mantenimiento: $e');
      return null;
    }
  }

  // Eliminar imagen
  Future<bool> eliminarImagen(String imageUrl) async {
    try {
      Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error al eliminar imagen: $e');
      return false;
    }
  }
}