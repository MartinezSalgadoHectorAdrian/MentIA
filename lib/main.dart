import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:primeraapp2/screens/WelcomeScreen.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/comunidad_screen.dart';
import 'screens/red_apoyo_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Verifica si Firebase ya está inicializado
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Si ya está inicializado, ignora el error
    if (e.toString().contains('already exists')) {
      // Opcional: imprimir aviso si quieres
      debugPrint('Firebase ya estaba inicializado.');
    } else {
      rethrow;
    }
  }

  runApp(const MentIAApp());
}


class MentIAApp extends StatelessWidget {
  const MentIAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MentIA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primaryColor: const Color(0xFFA6D4CB),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/comunidad': (context) => const ComunidadScreen(),
        '/red_apoyo': (context) => const RedApoyoScreen(),
        '/welcome': (context) => const WelcomeScreen(),

      },
    );
  }
}
