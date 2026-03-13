import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dueno.dart';

/// Servicio de autenticación que maneja todas las operaciones
/// relacionadas con Firebase Auth.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Obtiene el usuario actualmente autenticado
  User? get currentUser => _auth.currentUser;

  /// Stream que emite cambios en el estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Inicia sesión con email y contraseña
  /// 
  /// Retorna [UserCredential] si el login es exitoso.
  /// Lanza [FirebaseAuthException] si hay un error.
  Future<UserCredential> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('[AuthService] Login exitoso para: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      print('[AuthService] Error en login: ${e.code} - ${e.message}');
      throw _mapAuthError(e.code);
    } catch (e) {
      print('[AuthService] Error inesperado en login: $e');
      throw 'Error al iniciar sesión. Por favor intenta de nuevo.';
    }
  }

  /// Registra un nuevo usuario con email y contraseña
  /// 
  /// Además de crear el usuario en Firebase Auth, guarda
  /// la información adicional en Firestore.
  Future<UserCredential> registro({
    required String email,
    required String password,
    required String nombre,
    String telefono = '',
    String domicilio = '',
    String fotoUrl = '',
  }) async {
    try {
      // Crear usuario en Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Guardar información adicional en Firestore
      if (credential.user != null) {
        final dueno = Dueno(
          id: credential.user!.uid,
          userId: credential.user!.uid,
          nombre: nombre,
          email: email.trim(),
          telefono: telefono,
          domicilio: domicilio,
          fotoUrl: fotoUrl,
          rol: 'cliente',
        );

        await _firestore
            .collection('usuarios')
            .doc(credential.user!.uid)
            .set(dueno.toMap());

        print('[AuthService] Usuario registrado: ${credential.user?.email}');
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      print('[AuthService] Error en registro: ${e.code} - ${e.message}');
      throw _mapAuthError(e.code);
    } catch (e) {
      print('[AuthService] Error inesperado en registro: $e');
      throw 'Error al crear la cuenta. Por favor intenta de nuevo.';
    }
  }

  /// Cierra la sesión del usuario actual
  Future<void> logout() async {
    try {
      await _auth.signOut();
      print('[AuthService] Sesión cerrada exitosamente');
    } catch (e) {
      print('[AuthService] Error al cerrar sesión: $e');
      throw 'Error al cerrar sesión';
    }
  }

  /// Obtiene la información del dueño desde Firestore
  Future<Dueno?> obtenerDueno(String userId) async {
    try {
      final doc = await _firestore.collection('usuarios').doc(userId).get();
      if (doc.exists) {
        return Dueno.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('[AuthService] Error al obtener dueño: $e');
      return null;
    }
  }

  /// Verifica si el usuario actual es administrador
  Future<bool> esAdmin() async {
    if (currentUser == null) return false;
    final dueno = await obtenerDueno(currentUser!.uid);
    return dueno?.esAdmin ?? false;
  }

  /// Mapea los códigos de error de Firebase a mensajes amigables
  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo electrónico.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este correo electrónico.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Intenta más tarde.';
      case 'invalid-credential':
        return 'Credenciales inválidas. Verifica tu correo y contraseña.';
      default:
        return 'Error de autenticación. Por favor intenta de nuevo.';
    }
  }
}
