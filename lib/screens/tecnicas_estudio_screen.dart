import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pantalla principal de la sección “Técnicas de Estudio”.
///
/// Esta interfaz presenta una lista interactiva de técnicas de estudio,
/// permitiendo al usuario explorar métodos de aprendizaje, buscarlos
/// según el problema que resuelven, y marcarlos como favoritos.
///
/// Cada técnica contiene información breve y un detalle ampliado que
/// se muestra en un cuadro de diálogo al tocarla.
///
/// Autor: *Héctor Adrián Martínez Salgado*  
/// Fecha: *Octubre 2025*
class TecnicasEstudioScreen extends StatefulWidget {
  const TecnicasEstudioScreen({super.key});

  @override
  State<TecnicasEstudioScreen> createState() => _TecnicasEstudioScreenState();
}

/// Estado de la pantalla [TecnicasEstudioScreen].
///
/// Gestiona la lógica de búsqueda, el listado de técnicas,
/// las técnicas favoritas y la visualización de los detalles.
class _TecnicasEstudioScreenState extends State<TecnicasEstudioScreen> {
  // Controlador para el campo de texto de búsqueda.
  final TextEditingController _busquedaController = TextEditingController();

  // Filtro que almacena el texto actual ingresado por el usuario.
  String filtro = '';

  /// Lista estática de técnicas de estudio disponibles.
  ///
  /// Cada técnica se representa con un mapa que contiene:
  /// - título
  /// - descripción breve
  /// - problema que resuelve
  /// - detalle ampliado
  /// - ícono y color de fondo
  final List<Map<String, dynamic>> tecnicas = [
    {
      'titulo': 'Pomodoro',
      'descripcionCorta': 'Estudia 25 min + 5 de descanso.',
      'problema': 'Procrastinación',
      'detalle':
          'Trabaja 25 minutos sin distracciones, descansa 5. Tras 4 ciclos, descansa 15–30 min. Mejora la concentración y reduce la fatiga mental.',
      'icon': Icons.timer,
      'color': const Color(0xFFA6D4CB),
    },
    {
      'titulo': 'FlashCards',
      'descripcionCorta': 'Pregunta de un lado, respuesta del otro.',
      'problema': 'Mala Memoria',
      'detalle':
          'Las flashcards ayudan a memorizar información con repeticiones espaciadas. Son ideales para exámenes o vocabulario. Usa apps como Anki o Quizlet.',
      'icon': Icons.style,
      'color': const Color(0xFFF2F2F2),
    },
    {
      'titulo': 'Feynman Technique',
      'descripcionCorta': 'Explica como si fuera a un niño.',
      'problema': 'Mala Comprensión',
      'detalle':
          'Si puedes explicar un tema de forma simple, realmente lo entiendes. Detecta lagunas de conocimiento y mejora tu comprensión explicando con tus propias palabras.',
      'icon': Icons.school,
      'color': const Color(0xFF3B3B3B),
      'textoColor': Colors.white,
    },
    {
      'titulo': 'Mapas mentales',
      'descripcionCorta': 'Conecta ideas visualmente.',
      'problema': 'Desorganización mental',
      'detalle':
          'Organiza ideas en un diagrama con conceptos principales y secundarios. Usa colores, formas y líneas para recordar mejor y estructurar tus ideas.',
      'icon': Icons.device_hub,
      'color': const Color(0xFFA6D4CB),
    },
    {
      'titulo': 'Estudio Intercalado',
      'descripcionCorta': 'Alterna temas diferentes en una sesión.',
      'problema': 'Estancamiento en un solo tema',
      'detalle':
          'Estudiar varios temas en bloques alternos mejora la retención a largo plazo y la adaptabilidad al aplicar conocimientos en contextos variados.',
      'icon': Icons.shuffle,
      'color': const Color(0xFFF2F2F2),
    },
    {
      'titulo': 'Repetición Espaciada',
      'descripcionCorta': 'Repasa en intervalos crecientes.',
      'problema': 'Olvido rápido',
      'detalle':
          'Consiste en repasar contenido justo antes de olvidarlo. Ayuda a transferir información de la memoria de corto plazo a la de largo plazo. Usar apps como Anki lo facilita.',
      'icon': Icons.update,
      'color': const Color(0xFFA6D4CB),
    },
    {
      'titulo': 'Cornell Notes',
      'descripcionCorta': 'Divide la hoja en tres secciones clave.',
      'problema': 'Toma de apuntes ineficaz',
      'detalle':
          'Usa una columna para apuntes, otra para preguntas clave, y una parte inferior para un resumen. Mejora la organización, comprensión y repaso del contenido.',
      'icon': Icons.notes,
      'color': const Color(0xFF3B3B3B),
      'textoColor': Colors.white,
    },
    {
      'titulo': 'Estudio Activo',
      'descripcionCorta': 'Recupera información sin verla.',
      'problema': 'Lectura pasiva',
      'detalle':
          'En lugar de releer, intenta recordar conceptos desde cero. Ayuda a consolidar conocimientos de forma más profunda y efectiva.',
      'icon': Icons.psychology,
      'color': const Color(0xFFF2F2F2),
    },
  ];

  // Lista de técnicas marcadas como favoritas por el usuario.
  List<Map<String, dynamic>> tecnicasFavoritas = [];

  /// Muestra un cuadro de diálogo con el detalle completo de una técnica.
  ///
  /// [titulo]: nombre de la técnica.
  /// [descripcion]: texto con la explicación completa.
  void _mostrarDetalle(BuildContext context, String titulo, String descripcion) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Botón de cerrar en la esquina superior.
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              // Título de la técnica.
              Text(
                titulo,
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              // Descripción detallada de la técnica.
              Text(
                descripcion,
                style: GoogleFonts.poppins(fontSize: 14),
                textAlign: TextAlign.justify,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: Text(
          'Técnicas de Estudio',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFA6D4CB),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Sección de técnicas favoritas
            if (tecnicasFavoritas.isNotEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Técnicas que te han servido:',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    // Carrusel horizontal de tarjetas pequeñas
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: tecnicasFavoritas.length,
                        itemBuilder: (context, index) {
                          final t = tecnicasFavoritas[index];
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.pinkAccent.shade100,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                t['titulo'] ?? '',
                                style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            // Campo de búsqueda
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _busquedaController,
                  decoration: const InputDecoration(
                    hintText: 'Buscar técnica o problema...',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Color(0xFF3B3B3B)),
                  ),
                  // Actualiza el filtro al escribir
                  onChanged: (value) =>
                      setState(() => filtro = value.toLowerCase()),
                ),
              ),
            ),

            // Listado dinámico de técnicas
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: tecnicas
                    // Filtra por texto ingresado en la búsqueda
                    .where((t) =>
                        (t['titulo'] ?? '')
                            .toLowerCase()
                            .contains(filtro) ||
                        (t['problema'] ?? '')
                            .toLowerCase()
                            .contains(filtro))
                    .map(
                      (t) => GestureDetector(
                        // Muestra el detalle al tocar la tarjeta
                        onTap: () => _mostrarDetalle(
                            context, t['titulo'] ?? '', t['detalle'] ?? ''),
                        child: Stack(
                          children: [
                            // Tarjeta de la técnica
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: t['color'] ?? Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Ícono representativo
                                  Icon(
                                    t['icon'],
                                    size: 32,
                                    color: (t['textoColor'] ?? Colors.black)
                                        .withOpacity(0.8),
                                  ),
                                  const SizedBox(width: 12),
                                  // Texto informativo
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t['titulo'] ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: t['textoColor'] ??
                                                Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          t['descripcionCorta'] ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: t['textoColor'] ??
                                                Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Problema que evita: ${t['problema'] ?? 'No definido'}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: (t['textoColor'] ??
                                                    Colors.black)
                                                .withOpacity(0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Botón de favorito (estrella)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                icon: Icon(
                                  tecnicasFavoritas.contains(t)
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: tecnicasFavoritas.contains(t)
                                      ? Colors.amber.shade700
                                      : Colors.grey,
                                ),
                                // Agrega o quita la técnica de favoritos
                                onPressed: () {
                                  setState(() {
                                    if (tecnicasFavoritas.contains(t)) {
                                      tecnicasFavoritas.remove(t);
                                    } else {
                                      tecnicasFavoritas.add(t);
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
