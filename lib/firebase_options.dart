// Archivo generado por FlutterFire CLI.
// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Clase que contiene la configuración predeterminada de Firebase
/// para cada plataforma soportada por la aplicación Flutter.
///
/// Esta clase permite inicializar Firebase de manera sencilla y segura:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  /// Retorna automáticamente la configuración adecuada según
  /// la plataforma en la que se está ejecutando la app.
  ///
  /// - Web -> `web`
  /// - Android -> `android`
  /// - iOS, macOS, Windows, Linux -> arroja error si no se ha configurado.
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para iOS. '
          'Puedes reconfigurarlo ejecutando nuevamente FlutterFire CLI.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para macOS. '
          'Puedes reconfigurarlo ejecutando nuevamente FlutterFire CLI.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para Windows. '
          'Puedes reconfigurarlo ejecutando nuevamente FlutterFire CLI.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para Linux. '
          'Puedes reconfigurarlo ejecutando nuevamente FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no soporta esta plataforma.',
        );
    }
  }

  /// Configuración de Firebase para Web
  ///
  /// Incluye:
  /// - apiKey: clave pública de Firebase
  /// - appId: identificador único de la aplicación
  /// - messagingSenderId: ID para FCM
  /// - projectId: ID del proyecto Firebase
  /// - authDomain: dominio para autenticación web
  /// - storageBucket: ubicación del almacenamiento en Firebase
  /// - measurementId: ID de Google Analytics
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCif2Ph1sXFijZy_bnvtVgQ8OkiCC26fCc',
    appId: '1:486784804246:web:e69b205222432ae937a9b7',
    messagingSenderId: '486784804246',
    projectId: 'mentia-ff0b1',
    authDomain: 'mentia-ff0b1.firebaseapp.com',
    storageBucket: 'mentia-ff0b1.appspot.com', // ✅ CORREGIDO
    measurementId: 'G-BN9B3JRFGV',
  );

  /// Configuración de Firebase para Android
  ///
  /// Incluye:
  /// - apiKey: clave pública de Firebase
  /// - appId: identificador único de la aplicación Android
  /// - messagingSenderId: ID para FCM
  /// - projectId: ID del proyecto Firebase
  /// - storageBucket: ubicación del almacenamiento en Firebase
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAsxzYyQ9Ld1DXvJQ0FzaPVfP52DxcLwz0',
    appId: '1:486784804246:android:16cba413229f5b4d37a9b7',
    messagingSenderId: '486784804246',
    projectId: 'mentia-ff0b1',
    storageBucket: 'mentia-ff0b1.appspot.com', // ✅ CORREGIDO
  );
}
