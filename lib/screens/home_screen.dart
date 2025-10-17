// Archivo: home_screen.dart
// Descripción: Pantalla principal de la aplicación que muestra el panel de usuario, 
//              avatar, emojis de estado emocional, menú de funcionalidades, navegación 
//              a diferentes secciones (Diario, Planificación, Rutinas, Comunidad, etc.) 
//              y gestión de perfil con Firebase Auth, Firestore y SharedPreferences.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Importación de pantallas secundarias
import 'package:primeraapp2/screens/ProblemasComunesScreen.dart';
import 'package:primeraapp2/screens/grafica_emocional_screen.dart';
import 'package:primeraapp2/screens/gestionar_materias_screen.dart';
import 'package:primeraapp2/screens/planificar_screen.dart';
import 'package:primeraapp2/screens/red_apoyo_screen.dart';
import 'package:primeraapp2/screens/login_screen.dart';
import 'package:primeraapp2/screens/NotasGuardadasScreen.dart';
import 'package:primeraapp2/screens/tecnicas_estudio_screen.dart';
import 'package:primeraapp2/screens/comunidad_screen.dart';
import 'package:primeraapp2/widgets/emojis_widgets.dart';
import 'rutinas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Nombre de usuario para mostrar en la UI
  String username = 'Usuario';

  // Índice del item seleccionado en el bottom navigation
  int _selectedIndex = 0;

  // Usuario actualmente autenticado con Firebase
  User? user;

  // Imagen seleccionada por el usuario para mostrar en el panel
  File? _imagenSeleccionada;

  // Contador opcional de problemas superados (puede usarse en gamificación)
  int problemasSuperados = 0;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      fetchUsername(); // Trae el nombre de usuario desde Firestore
    }

    _cargarImagenGuardada(); // Carga la imagen guardada en SharedPreferences
  }

  /// Obtiene el nombre de usuario desde Firestore
  Future<void> fetchUsername() async {
    final doc = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user!.uid)
        .get();
    if (doc.exists && mounted) {
      setState(() {
        username = doc.data()?['username'] ?? 'Usuario';
      });
    }
  }

  /// Permite al usuario seleccionar una imagen desde la galería
  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('rutaImagen_${user!.uid}', pickedFile.path);
      setState(() {
        _imagenSeleccionada = File(pickedFile.path);
      });
    }
  }

  /// Carga la imagen previamente seleccionada guardada en SharedPreferences
  Future<void> _cargarImagenGuardada() async {
    final prefs = await SharedPreferences.getInstance();
    final ruta = prefs.getString('rutaImagen_${user!.uid}');
    if (ruta != null && File(ruta).existsSync()) {
      setState(() {
        _imagenSeleccionada = File(ruta);
      });
    }
  }

  /// Genera un avatar circular con color aleatorio basado en el UID
  Widget _buildRandomAvatar(String uid, String username) {
    final List<Color> colors = [
      Colors.redAccent,
      Colors.blueAccent,
      Colors.greenAccent,
      Colors.orangeAccent,
      Colors.purpleAccent,
      Colors.teal,
      Colors.indigo,
      Colors.deepPurpleAccent,
      Colors.brown,
      Colors.pinkAccent,
    ];

    // Genera un hash simple a partir del UID para seleccionar color
    int hash = uid.codeUnits.fold(0, (prev, el) => prev + el);
    Color bgColor = colors[hash % colors.length];

    // Inicial del nombre
    String initial = username.isNotEmpty ? username[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: 24,
      backgroundColor: bgColor,
      child: Text(initial,
          style: GoogleFonts.poppins(fontSize: 20, color: Colors.white)),
    );
  }

  /// Construye un item del bottom navigation
  Widget _buildNavItem(IconData icon, String label, int index, BuildContext context) {
    final isSelected = index == _selectedIndex;
    return GestureDetector(
      onTap: () {
        // Navegación condicional según el índice
        if (index == 2) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ComunidadScreen()));
        } else if (index == 3) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const RedApoyoScreen()));
        } else if (index == 1) {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => const RutinasScreen()));
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFFA6D4CB) : Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? const Color(0xFFA6D4CB) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Construye un tile cuadrado para el GridView de funcionalidades
  Widget _buildTile(
      String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: const Color(0xFF3B3B3B)),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = user?.uid ?? '0';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.black87),
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black87),
            onPressed: () {
              // Modal de configuración con "Acerca de" y "Créditos"
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text("Acerca de la app"),
                        onTap: () {
                          Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Acerca de la app"),
                              content: SingleChildScrollView(
                                child: const Text(
                                  "Versión 1.2.0\n\n"
                                  "MentIA fue creada con el propósito de brindar apoyo emocional y académico, "
                                  "ayudando a las personas a gestionar sus emociones, reducir el estrés y mejorar su bienestar.\n\n"
                                  "El desarrollo de esta aplicación tomó alrededor de medio año, reflejando dedicación, "
                                  "investigación y pasión por la salud mental y el acompañamiento estudiantil.\n\n"
                                  "Seguiremos mejorando con base en tu retroalimentación.",
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cerrar"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.people),
                        title: const Text("Créditos"),
                        onTap: () {
                          Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Créditos"),
                              content: SingleChildScrollView(
                                child: const Text(
                                  "👨‍💻 Desarrollador principal:\n"
                                  "Martínez Salgado Héctor Adrián\n\n"
                                  "🔎 Investigador:\n"
                                  "Jesús Ramírez Camacho\n\n"
                                  "🎨 Diseñadora:\n"
                                  "Ruth Díaz\n\n"
                                  "💙 Apoyo emocional al desarrollador:\n"
                                  "Héctor Chávez Jiménez\n\n"
                                  "🧠 Psicólogas asociadas a la creación de la app:\n"
                                  "• Sara Cruz Solís\n"
                                  "• Stheppany Castro del Ángel\n"
                                  "• Fernanda Salgado Morales\n\n"
                                  "🙏 Agradecimientos especiales:\n"
                                  "• Gata Chikys 🐾\n"
                                  "• Novia Amy Melanye 💕\n"
                                  "• Padres Samantha y Victoriano ❤️",
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cerrar"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Imagen de fondo
          Positioned.fill(
            child: Image.asset('assets/bg_tec.jpg', fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar, nombre y contador
                Row(
                  children: [
                    _buildRandomAvatar(uid, username),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Hola, $username.',
                        style: GoogleFonts.poppins(
                            fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Image.asset('assets/brain_advice.png', height: 55, width: 55),
                  ],
                ),
                const SizedBox(height: 16),
                const EmojisWidget(), // Widget de emojis de estado emocional
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      // Tile para seleccionar imagen personal
                      GestureDetector(
                        onTap: _seleccionarImagen,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(16),
                            image: _imagenSeleccionada != null
                                ? DecorationImage(
                                    image: FileImage(_imagenSeleccionada!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _imagenSeleccionada == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.favorite,
                                        size: 36, color: Colors.pinkAccent),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Agrega algo que amas',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14, fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Una persona, lugar o recuerdo\nque te inspire',
                                      style: GoogleFonts.poppins(fontSize: 12),
                                      textAlign: TextAlign.center,
                                    )
                                  ],
                                )
                              : null,
                        ),
                      ),
                      // Resto de tiles con navegación a pantallas específicas
                      _buildTile('Diario', 'Escribe cómo te sentiste',
                          Icons.book, const Color(0xFFA6D4CB), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NotasGuardadasScreen()));
                      }),
                      _buildTile('Planifica', 'exámenes, entregas etc.',
                          Icons.edit, const Color(0xFFF2F2F2), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PlanificarScreen()));
                      }),
                      _buildTile('Tu progreso emocional', 'Gráfica semanal',
                          Icons.auto_graph, const Color(0xFFA6D4CB), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const GraficaEmocionalScreen()));
                      }),
                      _buildTile('Aprende', 'Técnicas de estudio', Icons.school,
                          const Color(0xFFF2F2F2), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const TecnicasEstudioScreen()));
                      }),
                      _buildTile('Gestiona', 'Tus materias', Icons.calendar_today,
                          const Color(0xFFA6D4CB), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const GestionarMateriasScreen()));
                      }),
                      _buildTile('Problemas Comunes', 'Consejos',
                          Icons.report_problem, const Color(0xFFA6D4CB), () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ProblemasComunesScreen()));
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3B3B3B),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(Icons.home, 'Inicio', 0, context),
              _buildNavItem(Icons.fitness_center, 'Rutinas', 1, context),
              _buildNavItem(Icons.group, 'Comunidad', 2, context),
              _buildNavItem(Icons.favorite, 'Ayuda', 3, context),
            ],
          ),
        ),
      ),
    );
  }
}
