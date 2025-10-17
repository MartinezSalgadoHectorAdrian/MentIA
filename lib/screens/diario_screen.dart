import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

/// @class DiarioScreen
/// Pantalla principal del diario emocional del usuario.
///
/// Funcionalidades:
/// - Permite al usuario escribir sus emociones y pensamientos diarios.
/// - Guarda las entradas en Firebase Firestore asociadas al usuario autenticado.
/// - Obtiene un consejo emocional personalizado mediante la API de OpenAI.
/// - Muestra la entrada guardada y el consejo recibido de manera visual y clara.
class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});

  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

/// @class _DiarioScreenState
/// Estado de la pantalla `DiarioScreen`.
///
/// Maneja la lógica de:
/// - Captura de texto del usuario.
/// - Validación y guardado en Firestore.
/// - Comunicación con la API de OpenAI para obtener consejos emocionales.
/// - Actualización de la interfaz según el estado de la entrada (guardada, cargando, editable).
class _DiarioScreenState extends State<DiarioScreen> {
  /// Controlador del campo de texto principal.
  final TextEditingController _controller = TextEditingController();

  /// Indica si la entrada actual ya fue guardada.
  bool _guardado = false;

  /// Contiene el consejo recibido de la IA.
  String _consejo = '';

  /// Indica si se está cargando la respuesta de la IA.
  bool _cargando = false;

  /// Fecha y hora en que se guardó la entrada.
  DateTime? _fechaGuardada;

  /// Sugerencias rápidas que el usuario puede seleccionar para iniciar su entrada.
  final List<String> sugerencias = [
    'No me siento bien.',
    'Hoy fue un mal día.',
    'Me siento feliz hoy.',
    'No sé cómo describirlo, solo fue confuso.',
    'Hoy fue un día tranquilo.',
  ];

  /// Guarda la entrada del usuario en Firestore y solicita un consejo emocional a la IA.
  ///
  /// Validaciones:
  /// - El texto no debe estar vacío ni tener menos de 5 caracteres.
  /// - Si falla la validación, muestra un `SnackBar` al usuario.
  ///
  /// Flujo:
  /// 1. Obtiene el texto del controlador.
  /// 2. Cambia el estado a `_cargando = true`.
  /// 3. Solicita consejo a la IA mediante `_obtenerConsejoIA`.
  /// 4. Guarda la entrada y el consejo en Firestore.
  /// 5. Actualiza la interfaz mostrando la entrada guardada y el consejo.
  Future<void> _guardarEntrada() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty || texto.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe algo más significativo.')),
      );
      return;
    }

    setState(() {
      _cargando = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    final fechaActual = DateTime.now();

    // Solicita consejo emocional a la IA
    final consejoIA = await _obtenerConsejoIA(texto);

    // Guarda la entrada y consejo en Firestore
    await FirebaseFirestore.instance.collection('diarios').add({
      'uid': uid,
      'texto': texto,
      'consejo': consejoIA,
      'fecha': Timestamp.fromDate(fechaActual),
    });

    setState(() {
      _guardado = true;
      _consejo = consejoIA;
      _cargando = false;
      _fechaGuardada = fechaActual;
    });
  }

  /// Obtiene un consejo emocional a partir del texto del usuario mediante la API de OpenAI.
  ///
  /// @param texto Texto ingresado por el usuario.
  /// @return `String` con el consejo emocional generado por la IA.
  ///
  /// Maneja errores de conexión y respuesta de la API.
  Future<String> _obtenerConsejoIA(String texto) async {
    const apiKey = 'sk-REEMPLAZA_POR_TU_API_KEY';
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
              "content": "Eres un asistente que da consejos emocionales breves y útiles según lo que el usuario escribió en su diario."
            },
            {
              "role": "user",
              "content": texto
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        return 'No se pudo obtener un consejo en este momento. Intenta más tarde.';
      }
    } catch (e) {
      return 'Error de conexión. Verifica tu internet.';
    }
  }

  /// Construye la interfaz de usuario de la pantalla.
  ///
  /// Componentes principales:
  /// - Fondo personalizado con imagen (`bg_diario.jpg`).
  /// - Campo de texto para capturar la entrada del usuario.
  /// - Chips de sugerencias rápidas.
  /// - Botón para guardar la entrada.
  /// - Indicador de carga mientras se obtiene el consejo de la IA.
  /// - Visualización de la entrada guardada y el consejo.
  @override
  Widget build(BuildContext context) {
    final fechaHoraStr = _fechaGuardada != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(_fechaGuardada!)
        : '';

    return Scaffold(
      backgroundColor: const Color(0xFF3B3B3B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Imagen de fondo
            Positioned.fill(
              child: Image.asset('assets/bg_diario.jpg', fit: BoxFit.cover),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título de la pantalla
                  Text(
                    'Escribe lo que sientes hoy',
                    style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  // Fecha de la última entrada guardada
                  if (_fechaGuardada != null)
                    Text(
                      'Guardado el: $fechaHoraStr',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 13),
                    ),
                  const SizedBox(height: 16),
                  // Chips de sugerencias rápidas
                  if (!_guardado)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: sugerencias.map((sugerencia) {
                        return GestureDetector(
                          onTap: () => setState(() => _controller.text = sugerencia),
                          child: Chip(
                            label: Text(sugerencia),
                            backgroundColor: Colors.white.withOpacity(0.8),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  // Campo de texto principal para la entrada del usuario
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFA6D4CB)),
                    ),
                    child: TextField(
                      controller: _controller,
                      maxLines: 8,
                      enabled: !_guardado,
                      style: const TextStyle(color: Colors.black87),
                      decoration: const InputDecoration(
                        hintText: 'Hoy me sentí... (mínimo 5 caracteres)',
                        hintStyle: TextStyle(color: Colors.black54),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Botón para guardar entrada
                  if (!_guardado && !_cargando)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _guardarEntrada,
                        icon: const Icon(Icons.save),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA6D4CB),
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 3,
                          shadowColor: Colors.black45,
                        ),
                        label: Text('Guardar entrada',
                            style: GoogleFonts.poppins(fontSize: 16)),
                      ),
                    ),
                  // Indicador de carga mientras se obtiene el consejo
                  if (_cargando)
                    const Padding(
                      padding: EdgeInsets.only(top: 20.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  // Visualización de entrada guardada y consejo
                  if (_guardado && !_cargando) ...[
                    const SizedBox(height: 30),
                    Center(
                      child: Column(
                        children: [
                          Image.asset('assets/brain_advice.png', height: 100),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFA6D4CB)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              _consejo,
                              style: GoogleFonts.poppins(
                                  fontSize: 16, color: Colors.black87),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    )
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
