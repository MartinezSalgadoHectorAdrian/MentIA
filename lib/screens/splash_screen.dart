import 'package:flutter/material.dart';

/// Pantalla inicial de la aplicación (Splash Screen).
///
/// Esta pantalla se muestra al iniciar la app y tiene un logo animado con efecto
/// de brillo. Tras 3 segundos, automáticamente redirige al usuario a la pantalla
/// de bienvenida (`/welcome`).
///
/// Autor: Héctor Adrián Martínez Salgado  
/// Fecha: Octubre 2025
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// Estado asociado a [SplashScreen].
///
/// Se encarga de manejar la animación del efecto de brillo y la navegación
/// automática después del tiempo definido.
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Controlador de animación para el efecto de brillo.
  late AnimationController _animController;

  // Animación de opacidad para el brillo.
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // Inicializa el controlador de animación con duración de 2 segundos.
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )
      // Repite la animación de forma inversa (va y viene).
      ..repeat(reverse: true);

    // Define la animación de brillo usando una curva suave.
    _glowAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    // Redirige automáticamente a la pantalla de bienvenida después de 3 segundos.
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, '/welcome');
    });
  }

  @override
  void dispose() {
    // Libera recursos del controlador al destruir el widget.
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtener ancho de pantalla para escalar elementos proporcionalmente.
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo decorativo de la pantalla
          Image.asset(
            'assets/bgrosa.jpg',
            fit: BoxFit.cover,
          ),

          // Columna central con logo animado y efecto de brillo
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de la app animado
              SizedBox(
                width: screenWidth * 0.92,
                height: screenWidth * 0.92,
                child: Image.asset(
                  'assets/MentIaLogo.gif',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),

              // Barra de brillo animada debajo del logo
              AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return Container(
                    width: screenWidth * 0.3,
                    height: screenWidth * 0.03,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      gradient: LinearGradient(
                        colors: [
                          // Cambio de opacidad dinámico con la animación
                          Colors.white.withOpacity(_glowAnimation.value * 0.3),
                          const Color(0xFFA6D4CB)
                              .withOpacity(_glowAnimation.value * 0.6),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          // Texto inferior fijo
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: const [
                Text(
                  'MentIA',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '"Un plan claro convierte los\nsueños en logros."',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
