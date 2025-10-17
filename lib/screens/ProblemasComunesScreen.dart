import 'dart:convert'; // Permite convertir datos entre JSON y objetos Dart
import 'package:flutter/material.dart'; // Framework principal de Flutter
import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore para base de datos
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Auth para autenticación
import 'package:google_fonts/google_fonts.dart'; // Uso de Google Fonts
import 'package:http/http.dart' as http; // HTTP para llamadas a API externa

/// Pantalla donde se muestran los problemas comunes del usuario,
/// permite reflexionar, recibir estrategias de IA y marcar problemas como superados.
class ProblemasComunesScreen extends StatefulWidget {
  const ProblemasComunesScreen({super.key});

  @override
  State<ProblemasComunesScreen> createState() => _ProblemasComunesScreenState();
}

/// Estado de la pantalla [ProblemasComunesScreen].
/// Contiene la lógica para manejar problemas, categorías, interacción con Firestore y OpenAI.
class _ProblemasComunesScreenState extends State<ProblemasComunesScreen> {
  /// UID del usuario autenticado en Firebase.
  final uid = FirebaseAuth.instance.currentUser?.uid;

  /// Contador de problemas que el usuario ha superado.
  int problemasSuperados = 0;

  /// Instancia de Firestore.
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Mapa que indica qué problemas han sido completados.
  /// Ejemplo: {'Reprobar un examen': true}
  Map<String, bool> problemasCompletados = {};

  /// Categoría seleccionada en el filtro.
  String categoriaSeleccionada = 'Todas';

  /// Lista de categorías disponibles.
  final List<String> categorias = ['Todas', 'Academia', 'Relaciones', 'Trabajo', 'Familia', 'Salud'];

  /// Lista de problemas con su ícono, título, explicación y categoría.
  final List<Map<String, dynamic>> problemas = [
    // ================== ACADEMIA ==================
    {
      'icon': Icons.school,
      'titulo': 'Reprobar un examen',
      'explicacion': 'Un examen no define tu inteligencia ni tu valor.',
      'categoria': 'Academia',
    },
    {
      'icon': Icons.sentiment_dissatisfied,
      'titulo': 'Estrés por exámenes o entregas',
      'explicacion': 'El estrés es normal, pero puedes gestionarlo eficazmente.',
      'categoria': 'Academia',
    },
    {
      'icon': Icons.book_outlined,
      'titulo': 'Procrastinar tareas',
      'explicacion': 'Postergar no ayuda; organiza tu tiempo con pequeños pasos.',
      'categoria': 'Academia',
    },
    {
      'icon': Icons.psychology,
      'titulo': 'Falta de concentración',
      'explicacion': 'Pequeñas pausas y técnicas de enfoque pueden ayudarte.',
      'categoria': 'Academia',
    },
    {
      'icon': Icons.lightbulb,
      'titulo': 'Dificultad para entender materias',
      'explicacion': 'Pide ayuda o busca recursos extra; aprender es un proceso.',
      'categoria': 'Academia',
    },
    {
      'icon': Icons.edit,
      'titulo': 'Olvidar tareas',
      'explicacion': 'Organiza tu tiempo y haz listas para no olvidar lo importante.',
      'categoria': 'Academia',
    },

    // ================== RELACIONES ==================
    {
      'icon': Icons.heart_broken,
      'titulo': 'Ruptura amorosa',
      'explicacion': 'El dolor es natural, pero no define tu futuro.',
      'categoria': 'Relaciones',
    },
    {
      'icon': Icons.people_alt,
      'titulo': 'Malentendidos con amigos/familia',
      'explicacion': 'La comunicación abierta evita conflictos prolongados.',
      'categoria': 'Relaciones',
    },
    {
      'icon': Icons.message,
      'titulo': 'Conflictos en redes sociales',
      'explicacion': 'Tomarte un respiro y reflexionar evita malentendidos.',
      'categoria': 'Relaciones',
    },
    {
      'icon': Icons.person_off,
      'titulo': 'Sentirse solo',
      'explicacion': 'Conectar con alguien de confianza ayuda a manejarlo.',
      'categoria': 'Relaciones',
    },
    {
      'icon': Icons.group,
      'titulo': 'Celos o comparaciones',
      'explicacion': 'Cada persona tiene su camino, enfócate en ti.',
      'categoria': 'Relaciones',
    },

    // ================== TRABAJO ==================
    {
      'icon': Icons.work_off,
      'titulo': 'Rechazo laboral',
      'explicacion': 'Cada rechazo es aprendizaje y oportunidad de mejorar.',
      'categoria': 'Trabajo',
    },
    {
      'icon': Icons.access_time,
      'titulo': 'Estrés laboral',
      'explicacion': 'Organiza tu tiempo y respira; no cargues todo solo.',
      'categoria': 'Trabajo',
    },
    {
      'icon': Icons.task,
      'titulo': 'Sobrecarga de responsabilidades',
      'explicacion': 'Prioriza tareas y pide ayuda cuando sea necesario.',
      'categoria': 'Trabajo',
    },
    {
      'icon': Icons.emoji_people,
      'titulo': 'Conflictos con compañeros',
      'explicacion': 'Comunicación clara y respeto mutuo resuelven conflictos.',
      'categoria': 'Trabajo',
    },
    {
      'icon': Icons.monetization_on,
      'titulo': 'Insatisfacción con salario',
      'explicacion': 'Explora tus opciones y negocia cuando sea posible.',
      'categoria': 'Trabajo',
    },

    // ================== FAMILIA ==================
    {
      'icon': Icons.event_busy,
      'titulo': 'Olvidar fechas importantes',
      'explicacion': 'Olvidar algo no te hace menos responsable.',
      'categoria': 'Familia',
    },
    {
      'icon': Icons.family_restroom,
      'titulo': 'Problemas con padres/hermanos',
      'explicacion': 'Escucha y comunica tus sentimientos con respeto.',
      'categoria': 'Familia',
    },
    {
      'icon': Icons.child_care,
      'titulo': 'Presión familiar',
      'explicacion': 'Explica tus límites y busca apoyo si lo necesitas.',
      'categoria': 'Familia',
    },

    // ================== SALUD ==================
    {
      'icon': Icons.local_hospital,
      'titulo': 'Ansiedad o ataques de pánico',
      'explicacion': 'Respira profundo y busca ayuda profesional si es necesario.',
      'categoria': 'Salud',
    },
    {
      'icon': Icons.bedtime,
      'titulo': 'Falta de sueño',
      'explicacion': 'Dormir bien mejora concentración y estado emocional.',
      'categoria': 'Salud',
    },
    {
      'icon': Icons.fastfood,
      'titulo': 'Hábitos poco saludables',
      'explicacion': 'Pequeños cambios diarios generan grandes resultados.',
      'categoria': 'Salud',
    },
    {
      'icon': Icons.fitness_center,
      'titulo': 'Falta de ejercicio',
      'explicacion': 'Mover el cuerpo mejora ánimo y energía.',
      'categoria': 'Salud',
    },
    {
      'icon': Icons.healing,
      'titulo': 'Enfermedades recurrentes',
      'explicacion': 'Sigue indicaciones médicas y cuida tu bienestar.',
      'categoria': 'Salud',
    },

    // ================== EMOCIONAL ==================
    {
      'icon': Icons.sentiment_very_dissatisfied,
      'titulo': 'Baja autoestima',
      'explicacion': 'Reconoce tus logros y date crédito por tus esfuerzos.',
      'categoria': 'Emocional',
    },
    {
      'icon': Icons.mood_bad,
      'titulo': 'Frustración constante',
      'explicacion': 'Toma pausas, respira y analiza soluciones paso a paso.',
      'categoria': 'Emocional',
    },
    {
      'icon': Icons.sos,
      'titulo': 'Sentimientos de culpa',
      'explicacion': 'Reflexiona y aprende de los errores sin castigarte.',
      'categoria': 'Emocional',
    },
    {
      'icon': Icons.question_mark,
      'titulo': 'Incertidumbre sobre el futuro',
      'explicacion': 'Planifica pequeñas metas para sentir control.',
      'categoria': 'Emocional',
    },
    {
      'icon': Icons.nightlight_round,
      'titulo': 'Aburrimiento o falta de motivación',
      'explicacion': 'Busca actividades que te apasionen o nuevos retos.',
      'categoria': 'Emocional',
    },
  ];

  /// Inicializa el estado y carga los problemas superados del usuario.
  @override
  void initState() {
    super.initState();
    _cargarProblemasSuperados();
  }

  /// Carga del usuario sus problemas completados y el contador de problemas superados.
  Future<void> _cargarProblemasSuperados() async {
    if (uid == null) return; // No hay usuario autenticado
    final doc = await firestore.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      setState(() {
        problemasSuperados = doc.data()?['problemas_superados'] ?? 0;
        final Map<String, dynamic>? map = doc.data()?['problemas'];
        if (map != null) {
          map.forEach((key, value) {
            problemasCompletados[key] = value ?? false;
          });
        }
      });
    }
  }

  /// Marca un problema como superado y actualiza Firestore.
  Future<void> _marcarSuperado(String titulo) async {
    if (uid == null) return;
    setState(() {
      problemasCompletados[titulo] = true;
      problemasSuperados++;
    });
    await firestore.collection('usuarios').doc(uid).update({
      'problemas_superados': problemasSuperados,
      'problemas': problemasCompletados,
    });
  }

  /// Llama a la API de OpenAI para generar estrategias personalizadas según
  /// el problema y la reflexión del usuario.
  Future<String> _obtenerConsejoIA(String problema, String reflexion) async {
    const apiKey = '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';
    const endpoint = 'https://api.openai.com/v1/chat/completions';

    try {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content": "Eres un asistente que da estrategias emocionales personalizadas según la reflexión del usuario sobre un problema."
            },
            {
              "role": "user",
              "content": "Problema: $problema. Reflexión del usuario: $reflexion. Devuelve las estrategias concretas y breves que creas necesarias recuerda no ser superficial se realista y empatica."
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        return 'No se pudo obtener un consejo en este momento.';
      }
    } catch (e) {
      return 'Error de conexión.';
    }
  }

  /// Abre un diálogo donde el usuario puede:
  /// 1️⃣ Reflexionar sobre el problema
  /// 2️⃣ Recibir estrategias de IA
  /// 3️⃣ Elegir estrategia y marcar como resuelto
  void _abrirProblema(Map<String, dynamic> problema) {
    final TextEditingController _reflexionController = TextEditingController();
    String estrategiasIA = '';
    bool cargando = false;
    String estrategiaElegida = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            // Paso 1: pedir reflexión
            if (estrategiasIA.isEmpty) {
              return Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Reflexiona sobre "${problema['titulo']}"',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reflexionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: "Escribe cómo te afecta este problema...",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA6D4CB)),
                        onPressed: () async {
                          if (_reflexionController.text.isEmpty) return;
                          setStateModal(() => cargando = true);
                          final consejo = await _obtenerConsejoIA(problema['titulo'], _reflexionController.text);
                          setStateModal(() {
                            estrategiasIA = consejo;
                            cargando = false;
                          });
                        },
                        child: cargando ? const CircularProgressIndicator(color: Colors.white) : const Text('Ver estrategias'),
                      ),
                    ],
                  ),
                ),
              );
            }
            // Paso 2: mostrar estrategias de IA para elegir
            else if (estrategiaElegida.isEmpty) {
              final estrategias = estrategiasIA.split(RegExp(r'\n|•')).where((e) => e.trim().isNotEmpty).toList();
              return Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Elige una estrategia para "${problema['titulo']}"',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          ...estrategias.map((e) {
                            return ListTile(
                              title: Text(e.trim()),
                              leading: const Icon(Icons.check_circle_outline, color: Color(0xFFA6D4CB)),
                              onTap: () {
                                setStateModal(() => estrategiaElegida = e.trim());
                              },
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            // Paso 3: mensaje final y opción de "Problema resuelto"
            else {
              return Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '¡Perfecto! Estrategia elegida:',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        estrategiaElegida,
                        style: GoogleFonts.poppins(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Cuando la pongas en práctica, marca "Problema resuelto".',
                        style: GoogleFonts.poppins(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () async {
                          // Guardar reflexión y estrategia en Firestore
                          await firestore.collection('usuarios').doc(uid).collection('problemas_reflexionados').add({
                            'titulo': problema['titulo'],
                            'reflexion': _reflexionController.text,
                            'estrategiaElegida': estrategiaElegida,
                            'consejoIA': estrategiasIA,
                            'resuelto': true,
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                          _marcarSuperado(problema['titulo']);
                          Navigator.pop(context);
                        },
                        child: const Text('Problema resuelto'),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }

  /// Muestra un diálogo con la explicación breve de un problema.
  void _mostrarExplicacion(String explicacion) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  explicacion,
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA6D4CB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  /// Construye la interfaz principal de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Filtrar problemas según categoría seleccionada
    final problemasFiltrados = categoriaSeleccionada == 'Todas'
        ? problemas
        : problemas.where((p) => p['categoria'] == categoriaSeleccionada).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: const Text('Problemas Comunes'),
        backgroundColor: const Color(0xFFA6D4CB),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // Dropdown para seleccionar categoría
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              value: categoriaSeleccionada,
              items: categorias
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => categoriaSeleccionada = value!),
              decoration: InputDecoration(
                labelText: 'Filtrar por categoría',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Contador de problemas superados
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  'Problemas superados: $problemasSuperados',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Lista de problemas
          Expanded(
            child: ListView.builder(
              itemCount: problemasFiltrados.length,
              itemBuilder: (context, index) {
                final problema = problemasFiltrados[index];
                final resuelto = problemasCompletados[problema['titulo']] ?? false;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: resuelto ? Colors.green[100] : Colors.white,
                  child: ListTile(
                    leading: Icon(problema['icon'], color: const Color(0xFFA6D4CB)),
                    title: Text(problema['titulo'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                    subtitle: Text(problema['categoria']),
                    trailing: IconButton(
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => _mostrarExplicacion(problema['explicacion']),
                    ),
                    onTap: () => _abrirProblema(problema),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
