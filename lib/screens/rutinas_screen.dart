import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pantalla principal de rutinas de relajación, respiración, motivación, etc.
///
/// Esta pantalla muestra diferentes categorías de ejercicios mentales y físicos.
/// Cada tarjeta abre un modal con ejercicios específicos y consejos.
/// Incluye una barra de navegación inferior para acceder a otras secciones.
class RutinasScreen extends StatefulWidget {
  const RutinasScreen({super.key});

  @override
  State<RutinasScreen> createState() => _RutinasScreenState();
}

class _RutinasScreenState extends State<RutinasScreen> {
  int _selectedIndex = 1; // Índice actual en la barra de navegación inferior

  /// Muestra un modal inferior con la lista de ejercicios según la categoría seleccionada.
  void _mostrarDetalle(BuildContext context, String titulo) {
    final ejercicios = _ejerciciosPorCategoria(titulo);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: GoogleFonts.poppins(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Genera una lista de ejercicios dinámicamente
              ...ejercicios.map((ej) => ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 8),
                    title: Text(
                      ej['titulo']!,
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    onTap: () => _mostrarEjercicio(
                        context,
                        ej['titulo']!,
                        ej['descripcion']!,
                        ej['consejo']!),
                  ))
            ],
          ),
        );
      },
    );
  }

  /// Muestra un cuadro de diálogo con la descripción y consejo de un ejercicio.
  void _mostrarEjercicio(BuildContext context, String titulo,
      String descripcion, String consejo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(titulo,
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(descripcion, style: GoogleFonts.poppins()),
            const SizedBox(height: 12),
            Text('💡 Consejo:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            Text(consejo, style: GoogleFonts.poppins()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar', style: GoogleFonts.poppins()),
          )
        ],
      ),
    );
  }

  /// Devuelve la lista de ejercicios correspondientes a una categoría específica.
  ///
  /// Cada ejercicio incluye:
  /// - `titulo`: Nombre del ejercicio
  /// - `descripcion`: Cómo realizarlo
  /// - `consejo`: Sugerencia adicional o contexto
  List<Map<String, String>> _ejerciciosPorCategoria(String titulo) {
    switch (titulo) {
      // --- CATEGORÍA: RESPIRACIÓN ---
      case 'Respiración':
        return [
          {
            'titulo': 'Respiración profunda',
            'descripcion':
                'Inhala profundamente por la nariz, mantén unos segundos y exhala lentamente.',
            'consejo':
                'Ideal para comenzar el día o antes de dormir para calmar la mente.'
          },
          {
            'titulo': 'Respiración diafragmática',
            'descripcion':
                'Coloca una mano en tu abdomen y otra en el pecho. Respira moviendo solo el abdomen.',
            'consejo':
                'Úsala cuando sientas ansiedad o estés por rendir un examen importante.'
          },
          {
            'titulo': 'Respiración 4-7-8',
            'descripcion':
                'Inhala por 4 segundos, mantén 7 segundos y exhala en 8 segundos.',
            'consejo':
                'Recomendada al sentir tensión o insomnio. Solo 2-3 ciclos son suficientes.'
          },
        ];

      // --- CATEGORÍA: MEDITACIÓN ---
      case 'Meditación':
        return [
          {
            'titulo': 'Meditación guiada',
            'descripcion':
                'Escucha una guía que te acompaña para concentrarte y relajar todo tu cuerpo.',
            'consejo':
                'Hazla con audífonos en un lugar tranquilo, preferiblemente por la mañana o noche.'
          },
          {
            'titulo': 'Escaneo corporal',
            'descripcion':
                'Cierra los ojos y recorre mentalmente cada parte de tu cuerpo, relajándola.',
            'consejo':
                'Ideal cuando sientas tensión acumulada. Realízala en tu cama o sillón.'
          },
          {
            'titulo': 'Meditación de gratitud',
            'descripcion':
                'Céntrate en tres cosas positivas de tu día o tu vida.',
            'consejo':
                'Hazla cada noche para cultivar una mentalidad positiva antes de dormir.'
          },
        ];

      // --- CATEGORÍA: RELAJACIÓN ---
      case 'Relajación':
        return [
          {
            'titulo': 'Estiramientos suaves',
            'descripcion':
                'Realiza movimientos lentos estirando brazos, cuello y espalda sin dolor.',
            'consejo':
                'Hazlos después de estudiar mucho tiempo o al despertar.'
          },
          {
            'titulo': 'Relajación muscular progresiva',
            'descripcion':
                'Tensa y relaja distintos grupos musculares, uno por uno.',
            'consejo':
                'Ideal para liberar estrés antes de dormir o tras un día pesado.'
          },
          {
            'titulo': 'Relajación con música',
            'descripcion':
                'Escucha música suave sentado o acostado, sin distracciones.',
            'consejo':
                'Puedes usar auriculares y cerrar los ojos para mayor inmersión.'
          },
        ];

      // --- CATEGORÍA: EJERCICIOS AL AIRE LIBRE ---
      case 'Ejercicios al aire libre':
        return [
          {
            'titulo': 'Caminata consciente',
            'descripcion':
                'Camina en un parque enfocándote en tu respiración y el entorno.',
            'consejo':
                'Hazlo durante 15-20 minutos para reducir ansiedad y conectar con la naturaleza.'
          },
          {
            'titulo': 'Yoga al aire libre',
            'descripcion':
                'Realiza una rutina básica de yoga en un espacio verde.',
            'consejo':
                'El contacto con el suelo y la naturaleza potencia la relajación.'
          },
          {
            'titulo': 'Ejercicio cardiovascular ligero',
            'descripcion':
                'Bicicleta o trote suave en exteriores mejora el estado de ánimo.',
            'consejo':
                'Ideal al amanecer o atardecer para liberar endorfinas.'
          },
        ];

      // --- CATEGORÍA: EJERCICIOS DE MOTIVACIÓN ---
      case 'Ejercicios de motivación':
        return [
          {
            'titulo': 'Rutina de poder',
            'descripcion':
                'Haz 1 minuto de saltos, flexiones o sentadillas rápidas.',
            'consejo':
                'Este boost de energía activa tu cuerpo y refuerza la autoconfianza.'
          },
          {
            'titulo': 'Afirmaciones con movimiento',
            'descripcion':
                'Repite frases motivadoras mientras haces estiramientos dinámicos.',
            'consejo':
                'El movimiento físico refuerza el mensaje emocional.'
          },
          {
            'titulo': 'Visualización activa',
            'descripcion':
                'Camina mientras visualizas tus metas logradas con emoción.',
            'consejo':
                'Combinar visualización + movimiento eleva tu motivación.'
          },
        ];

      // --- CATEGORÍA: EJERCICIOS DE CONCENTRACIÓN ---
      case 'Ejercicios de concentración':
        return [
          {
            'titulo': 'Mindfulness caminando',
            'descripcion':
                'Da pasos lentos prestando atención plena a cada movimiento.',
            'consejo':
                'Ayuda a entrenar la mente para regresar al momento presente.'
          },
          {
            'titulo': 'Atención al sonido',
            'descripcion':
                'Cierra los ojos y enfócate solo en los sonidos del entorno.',
            'consejo':
                'Entrena la capacidad de enfocar en estímulos seleccionados.'
          },
          {
            'titulo': 'Seguimiento visual',
            'descripcion':
                'Sigue con la mirada un objeto en movimiento suave por 1 minuto.',
            'consejo':
                'Fortalece el enfoque visual y reduce distracciones internas.'
          },
        ];

      default:
        return [];
    }
  }

  /// Construye una tarjeta (card) visual para cada categoría de rutina.
  Widget _buildTarjeta(BuildContext context, String titulo,
      String subtitulo, IconData icono, Color color,
      {Color textoColor = Colors.black}) {
    return GestureDetector(
      onTap: () => _mostrarDetalle(context, titulo),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, size: 32, color: textoColor.withOpacity(0.8)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textoColor)),
                  const SizedBox(height: 6),
                  Text(subtitulo,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: textoColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye los íconos y comportamiento de la barra de navegación inferior.
  Widget _buildNavItem(
      IconData icon, String label, int index, BuildContext context) {
    final isSelected = index == _selectedIndex;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });

        // Navegación entre pantallas
        if (index == 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (index == 2) {
          Navigator.pushNamed(context, '/comunidad');
        } else if (index == 3) {
          Navigator.pushNamed(context, '/red_apoyo');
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
              color:
                  isSelected ? const Color(0xFFA6D4CB) : Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color:
                  isSelected ? const Color(0xFFA6D4CB) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Construye el contenido visual de la pantalla principal.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // --- AppBar ---
      appBar: AppBar(
        title: Text('Ejercicios', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFFA6D4CB),
      ),

      // --- Cuerpo principal ---
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/bg_tec.jpg', fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Frase motivacional y logo
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'No eres lo que logras, eres lo que superas.',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: const Color(0xFF3B3B3B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Image.asset('assets/MentIA(1).png', height: 60),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- Tarjetas de categorías ---
                  _buildTarjeta(context, 'Respiración',
                      'Técnicas simples para calmar tu mente...',
                      Icons.air, const Color(0xFFA6D4CB)),
                  _buildTarjeta(context, 'Meditación',
                      'Meditaciones guiadas para reducir el estrés...',
                      Icons.self_improvement, const Color(0xFFF2F2F2)),
                  _buildTarjeta(context, 'Relajación',
                      'Libera tensiones y recarga energía.',
                      Icons.bedtime, const Color(0xFF3B3B3B),
                      textoColor: Colors.white),
                  _buildTarjeta(context, 'Ejercicios al aire libre',
                      'Activa cuerpo y mente en la naturaleza.',
                      Icons.park, const Color(0xFFA6D4CB)),
                  _buildTarjeta(context, 'Ejercicios de motivación',
                      'Actividades que aumentan tu estado de ánimo.',
                      Icons.bolt, const Color(0xFFF2F2F2)),
                  _buildTarjeta(context, 'Ejercicios de concentración',
                      'Técnicas para entrenar la atención.',
                      Icons.visibility, const Color(0xFF3B3B3B),
                      textoColor: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),

      // --- Barra de navegación inferior ---
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3B3B3B),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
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
