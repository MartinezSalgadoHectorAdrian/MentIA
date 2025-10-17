// notas_guardadas_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'diario_screen.dart'; // Pantalla para crear una nueva nota
import 'home_screen.dart';   // Pantalla principal de la app

/// Pantalla donde se muestran todas las notas guardadas por el usuario.
/// Incluye agrupación por fecha, colores según emoción y opción de eliminar.
class NotasGuardadasScreen extends StatelessWidget {
  const NotasGuardadasScreen({super.key});

  /// Obtiene las notas del usuario actual desde Firestore,
  /// ordenadas de la más reciente a la más antigua.
  Stream<QuerySnapshot> _obtenerNotasDelUsuario() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return FirebaseFirestore.instance
        .collection('diarios')
        .where('uid', isEqualTo: uid) // Solo notas del usuario actual
        .orderBy('fecha', descending: true) // Más recientes primero
        .snapshots();
  }

  /// Muestra un modal con los detalles de la nota seleccionada.
  /// Permite visualizar la fecha, el texto de la nota, el consejo de la IA
  /// y eliminar la nota si se desea.
  void _mostrarModal(BuildContext context, QueryDocumentSnapshot nota) {
    final timestamp = nota['fecha'] as Timestamp;
    final fechaFormateada = DateFormat('dd/MM/yyyy – HH:mm').format(timestamp.toDate());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Ajusta el tamaño al contenido
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Botón de cerrar modal
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 10),
                // Fecha de la nota
                Text('Fecha:', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(fechaFormateada, style: GoogleFonts.poppins(fontSize: 14)),
                const SizedBox(height: 12),
                // Texto de la nota
                Text('Nota:', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(nota['texto'] ?? '', style: GoogleFonts.poppins(fontSize: 14)),
                const SizedBox(height: 12),
                // Consejo generado por IA
                Text('Consejo IA:', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(nota['consejo'] ?? 'Sin consejo generado.', style: GoogleFonts.poppins(fontSize: 14)),
                const SizedBox(height: 20),
                // Botón para eliminar nota
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await nota.reference.delete();
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Nota eliminada.')),
                      );
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Eliminar nota'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  /// Determina el color del tile según palabras clave en el texto de la nota.
  /// Esto ayuda a visualizar rápidamente el estado emocional de la nota.
  Color _getTileColor(String texto) {
    final lower = texto.toLowerCase();

    // Palabras asociadas a emociones positivas, negativas, ansiosas, neutras o calmadas
    final positivas = ['feliz', 'content', 'emocion', 'alegr', 'entusias', 'animado','divertid','gracia','genial','positivo','eufor'];
    final negativas = ['triste','abrum','cansad','agotad','estres','mal','deprim','llor','enojad','desanim','molest','negativo'];
    final ansioso = ['ansios','nervios','inquiet','preocup','temor','incertidumbre'];
    final neutral = ['confus','neutro','normal','meh','ok','más o menos','regular'];
    final calma = ['tranquil','relaja','paz','calmad','seren','sosieg'];

    if (positivas.any((e) => lower.contains(e))) {
      return const Color(0xFFA6D4CB); // Verde claro
    } else if (negativas.any((e) => lower.contains(e))) {
      return const Color(0xFFF8C9C9); // Rojo claro
    } else if (ansioso.any((e) => lower.contains(e))) {
      return const Color(0xFFE0D6FF); // Morado claro
    } else if (calma.any((e) => lower.contains(e))) {
      return const Color(0xFFCCE5CD); // Verde muy suave
    } else if (neutral.any((e) => lower.contains(e))) {
      return const Color(0xFFF2F2F2); // Gris claro
    } else {
      return Colors.white; // Color por defecto
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoy = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF3B3B3B), // Fondo oscuro
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          ),
        ),
        title: Text('Diario', style: GoogleFonts.poppins(color: Colors.black)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<QuerySnapshot>(
            stream: _obtenerNotasDelUsuario(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final notas = snapshot.data?.docs ?? [];
              final Map<String, List<QueryDocumentSnapshot>> agrupadas = {};

              // Agrupa las notas por fecha
              for (var nota in notas) {
                final timestamp = nota['fecha'] as Timestamp;
                final fecha = DateFormat('dd/MM/yyyy').format(timestamp.toDate());
                agrupadas.putIfAbsent(fecha, () => []).add(nota);
              }

              // Asegura que el día actual aparezca aunque no tenga notas
              agrupadas.putIfAbsent(hoy, () => agrupadas[hoy] ?? []);

              final widgets = <Widget>[];

              // Mensaje motivador y botón para crear nueva nota
              widgets.addAll([
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Hoy es un buen día para cuidar tu mente 🧠',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DiarioScreen()),
                    );
                  },
                  child: Container(
                    height: 100,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFA6D4CB),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add, color: Colors.black87, size: 36),
                          const SizedBox(width: 12),
                          Text('Escribir nueva nota', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87)),
                        ],
                      ),
                    ),
                  ),
                ),
              ]);

              // Construye los widgets para cada grupo de notas por fecha
              widgets.addAll(agrupadas.entries.map((entry) {
                final fecha = entry.key;
                final notasDelDia = entry.value;

                if (notasDelDia.isEmpty) return const SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Encabezado de la fecha
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(fecha, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                    // Grid de notas del día
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: notasDelDia.map((doc) {
                        final texto = doc['texto'] ?? '';
                        final color = _getTileColor(texto);

                        return InkWell(
                          onTap: () => _mostrarModal(context, doc),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
                            ),
                            child: Text(texto, style: GoogleFonts.poppins(fontSize: 14)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              }));

              return ListView(children: widgets);
            },
          ),
        ),
      ),
    );
  }
}
