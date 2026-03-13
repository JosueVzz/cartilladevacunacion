// File generated based on google-services.json configuration.
// Este archivo contiene las opciones de configuración de Firebase para la app.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Opciones de configuración predeterminadas de Firebase para la plataforma actual.
///
/// Ejemplo de uso:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions no ha sido configurado para web - '
        'reconfigura usando FlutterFire CLI.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para iOS - '
          'reconfigura usando FlutterFire CLI.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para macOS - '
          'reconfigura usando FlutterFire CLI.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para Windows - '
          'reconfigura usando FlutterFire CLI.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para Linux - '
          'reconfigura usando FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no está soportado para esta plataforma.',
        );
    }
  }

  /// Configuración de Firebase para Android.
  /// Valores extraídos de google-services.json.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1PFNs4TYQo7zmPWHR_m2uK7N5aV-l_1I',
    appId: '1:1048930094358:android:7b6289ce10d66321ef1437',
    messagingSenderId: '1048930094358',
    projectId: 'cartilla-de-vacunacion-dad2f',
    storageBucket: 'cartilla-de-vacunacion-dad2f.firebasestorage.app',
  );
}
