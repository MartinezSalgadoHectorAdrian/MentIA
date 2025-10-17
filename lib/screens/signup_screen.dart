import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

/// Pantalla de registro de usuario.
///
/// Permite crear una nueva cuenta en la app MentIA, ingresando nombre de usuario,
/// correo electrónico y contraseña. Al registrarse exitosamente, guarda el nombre
/// de usuario en Firestore y redirige al usuario a la pantalla de login.
///
/// Autor: Héctor Adrián Martínez Salgado
/// Fecha: Octubre 2025
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

/// Estado de [SignupScreen] que maneja la lógica de registro y la UI.
class _SignupScreenState extends State<SignupScreen> {
  // Controladores para los campos de texto del formulario
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Mensaje de error o confirmación que se muestra al usuario
  String errorMessage = '';

  /// Registra un nuevo usuario usando Firebase Authentication.
  ///
  /// También guarda el nombre de usuario en Firestore bajo la colección 'usuarios'.
  /// Si el registro es exitoso, se muestra un mensaje y se redirige al login.
  /// Si ocurre un error, se muestra en pantalla.
  Future<void> register() async {
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // Guardar el nombre de usuario en Firestore con el UID del usuario
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(credential.user!.uid)
          .set({'username': usernameController.text.trim()});

      // Mostrar mensaje de éxito
      setState(() => errorMessage = 'Registro exitoso 🎉');

      // Redirigir al usuario a la pantalla de login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      // Captura errores de Firebase Auth y los muestra
      setState(() => errorMessage = e.message ?? 'Error inesperado');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo con imagen de la app
          Positioned.fill(
            child: Image.asset(
              'assets/bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Filtro oscuro para mejorar contraste del contenido
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Logo de la app
                    Image.asset('assets/cerebro.png', width: 120),
                    const SizedBox(height: 20),

                    // Título principal
                    Text(
                      "Crear cuenta en MentIA",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtítulo
                    Text(
                      "Regístrate para comenzar tu camino",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 32),

                    /// Contenedor del formulario
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          // Campo nombre de usuario
                          TextField(
                            controller: usernameController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person_outline,
                                  color: Colors.black54),
                              labelText: 'Nombre de usuario',
                              labelStyle: GoogleFonts.poppins(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Campo correo electrónico
                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.email_outlined,
                                  color: Colors.black54),
                              labelText: 'Correo electrónico',
                              labelStyle: GoogleFonts.poppins(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Campo contraseña
                          TextField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.lock_outline,
                                  color: Colors.black54),
                              labelText: 'Contraseña',
                              labelStyle: GoogleFonts.poppins(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Botón Crear cuenta con gradiente
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFA6D4CB), Color(0xFF6FB3A8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Crear cuenta',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          // Mostrar mensaje de error o éxito
                          if (errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              errorMessage,
                              style: GoogleFonts.poppins(color: Colors.red),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Botón para redirigir a login si ya tiene cuenta
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text(
                        '¿Ya tienes una cuenta? Inicia sesión aquí',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
