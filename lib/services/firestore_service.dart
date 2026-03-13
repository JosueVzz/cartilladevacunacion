import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/mascota.dart';
import '../models/vacuna.dart';
import '../models/dueno.dart';

/// Servicio que maneja todas las operaciones de Firestore
/// para mascotas, vacunas y usuarios.
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ==================== MASCOTAS ====================

  /// Crea una nueva mascota en Firestore
  Future<String> crearMascota(Mascota mascota) async {
    try {
      final docRef = await _firestore.collection('mascotas').add(mascota.toMap());
      print('[FirestoreService] Mascota creada con ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('[FirestoreService] Error al crear mascota: $e');
      throw 'Error al guardar la mascota. Por favor intenta de nuevo.';
    }
  }

  /// Actualiza una mascota existente
  Future<void> actualizarMascota(String id, Mascota mascota) async {
    try {
      await _firestore.collection('mascotas').doc(id).update(mascota.toMap());
      print('[FirestoreService] Mascota actualizada: $id');
    } catch (e) {
      print('[FirestoreService] Error al actualizar mascota: $e');
      throw 'Error al actualizar la mascota. Por favor intenta de nuevo.';
    }
  }

  /// Elimina una mascota y todas sus vacunas
  Future<void> eliminarMascota(String id) async {
    try {
      // Eliminar todas las vacunas de la mascota
      final vacunasSnapshot = await _firestore
          .collection('mascotas')
          .doc(id)
          .collection('vacunas')
          .get();

      for (var doc in vacunasSnapshot.docs) {
        await doc.reference.delete();
      }

      // Eliminar la mascota
      await _firestore.collection('mascotas').doc(id).delete();
      print('[FirestoreService] Mascota eliminada: $id');
    } catch (e) {
      print('[FirestoreService] Error al eliminar mascota: $e');
      throw 'Error al eliminar la mascota. Por favor intenta de nuevo.';
    }
  }

  /// Obtiene un Stream de mascotas filtradas por userId
  Stream<List<Mascota>> obtenerMascotas(String userId) {
    return _firestore
        .collection('mascotas')
        .where('duenoId', isEqualTo: userId)
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Mascota.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Obtiene todas las mascotas (para admin)
  Stream<List<Mascota>> obtenerTodasLasMascotas() {
    return _firestore
        .collection('mascotas')
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Mascota.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Obtiene una mascota por su ID
  Future<Mascota?> obtenerMascota(String id) async {
    try {
      final doc = await _firestore.collection('mascotas').doc(id).get();
      if (doc.exists) {
        return Mascota.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('[FirestoreService] Error al obtener mascota: $e');
      return null;
    }
  }

  // ==================== VACUNAS ====================

  /// Agrega una vacuna a una mascota
  Future<String> agregarVacuna(String mascotaId, Vacuna vacuna) async {
    try {
      final docRef = await _firestore
          .collection('mascotas')
          .doc(mascotaId)
          .collection('vacunas')
          .add(vacuna.toMap());
      print('[FirestoreService] Vacuna agregada con ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('[FirestoreService] Error al agregar vacuna: $e');
      throw 'Error al guardar la vacuna. Por favor intenta de nuevo.';
    }
  }

  /// Actualiza una vacuna existente
  Future<void> actualizarVacuna(
      String mascotaId, String vacunaId, Vacuna vacuna) async {
    try {
      await _firestore
          .collection('mascotas')
          .doc(mascotaId)
          .collection('vacunas')
          .doc(vacunaId)
          .update(vacuna.toMap());
      print('[FirestoreService] Vacuna actualizada: $vacunaId');
    } catch (e) {
      print('[FirestoreService] Error al actualizar vacuna: $e');
      throw 'Error al actualizar la vacuna. Por favor intenta de nuevo.';
    }
  }

  /// Elimina una vacuna
  Future<void> eliminarVacuna(String mascotaId, String vacunaId) async {
    try {
      await _firestore
          .collection('mascotas')
          .doc(mascotaId)
          .collection('vacunas')
          .doc(vacunaId)
          .delete();
      print('[FirestoreService] Vacuna eliminada: $vacunaId');
    } catch (e) {
      print('[FirestoreService] Error al eliminar vacuna: $e');
      throw 'Error al eliminar la vacuna. Por favor intenta de nuevo.';
    }
  }

  /// Obtiene un Stream de vacunas de una mascota
  Stream<List<Vacuna>> obtenerVacunas(String mascotaId) {
    return _firestore
        .collection('mascotas')
        .doc(mascotaId)
        .collection('vacunas')
        .orderBy('fechaAplicacion', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Vacuna.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // ==================== USUARIOS ====================

  /// Obtiene un Stream de todos los usuarios (para admin)
  Stream<List<Dueno>> obtenerUsuarios() {
    return _firestore
        .collection('usuarios')
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Dueno.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Obtiene las mascotas de un usuario específico
  Stream<List<Mascota>> obtenerMascotasDeUsuario(String userId) {
    return obtenerMascotas(userId);
  }

  // ==================== STORAGE ====================

  /// Sube una imagen a Firebase Storage y retorna la URL
  Future<String> subirImagen(File imagen, String carpeta, String nombre) async {
    try {
      final ref = _storage.ref().child('$carpeta/$nombre');
      final uploadTask = await ref.putFile(imagen);
      final url = await uploadTask.ref.getDownloadURL();
      print('[FirestoreService] Imagen subida: $url');
      return url;
    } catch (e) {
      print('[FirestoreService] Error al subir imagen: $e');
      throw 'Error al subir la imagen. Por favor intenta de nuevo.';
    }
  }
}
