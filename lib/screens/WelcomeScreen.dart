import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Pantalla de bienvenida de la aplicación.
///
/// Esta pantalla se muestra al iniciar la app.
/// Contiene un fondo decorativo y un botón animado que redirige al usuario
/// dependiendo de si ya ha iniciado sesión o no.
///
/// - Si el usuario ya está autenticado, se navega a `/home`.
/// - Si no ha iniciado sesión, se dirige a `/login`.
///
/// Autor: *Héctor Adrián Martínez Salgado*  
/// Fecha: *Octubre 2025*
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

/// Estado asociado a [WelcomeScreen].
///
/// Maneja la animación del botón y la lógica de navegación según el estado
/// de autenticación del usuario.
class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  // Controlador principal de la animación.
  late AnimationController _controller;

  // Animación de escala utilizada para crear el efecto de “rebote” en el botón.
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Inicializa el controlador de animación con duración de 2 segundos.
    // El parámetro "vsync" sincroniza la animación con el ciclo de renderizado
    // para optimizar el rendimiento.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )
      // Repite la animación de forma continua (va y viene).
      ..repeat(reverse: true);

    // Define la animación de escala (de 1.0 a 1.08) usando una curva suave.
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    // Libera los recursos del controlador cuando el widget se destruye.
    _controller.dispose();
    super.dispose();
  }

  /// Verifica si el usuario ya inició sesión y redirige según el caso.
  ///
  /// - Si [FirebaseAuth.instance.currentUser] no es nulo → `/home`
  /// - Si no hay usuario → `/login`
  void _irAdelante(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo de pantalla completo con una imagen local.
          Image.asset(
            'assets/Welcome.jpg',
            fit: BoxFit.cover,
          ),

          // Posiciona el botón animado en la parte inferior de la pantalla.
          Positioned(
            bottom: 50,
            left: 30,
            right: 30,
            child: ScaleTransition(
              // Aplica la animación de escala definida en [_scaleAnimation].
              scale: _scaleAnimation,
              child: ElevatedButton(
                onPressed: () => _irAdelante(context),

                // Estilo visual del botón
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA6D4CB),
                  shadowColor: const Color(0xFF3B3B3B).withOpacity(0.4),
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),

                // Texto del botón principal
                child: const Text(
                  "Vamos Juntos",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
