// nota_detalle_screen.dart
//
// Pantalla de detalle de una nota del diario emocional.
// Muestra el texto de la nota y el consejo generado por la IA.
// Autor: Martinez Salgado Hector Adrian
// Fecha: Oct 2025

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Pantalla que muestra los detalles de una nota individual.
///
/// Esta pantalla recibe un [DocumentSnapshot] de Firestore que contiene
/// la información de la nota, incluyendo el texto de la entrada y el
/// consejo generado por la IA. Se utiliza un diseño en capas con
/// imagen de fondo y tarjetas para resaltar cada sección.
class NotaDetalleScreen extends StatelessWidget {
  /// Documento de Firestore que contiene los datos de la nota.
  final DocumentSnapshot nota;

  /// Constructor de la pantalla de detalle de nota.
  ///
  /// Requiere un [DocumentSnapshot] [nota] con los campos:
  /// - `texto`: String, contenido de la nota.
  /// - `consejo`: String, consejo generado por la IA.
  const NotaDetalleScreen({super.key, required this.nota});

  @override
  Widget build(BuildContext context) {
    // Obtener los datos de la nota; si algún campo no existe, se asigna un string vacío.
    final String texto = nota['texto'] ?? '';
    final String consejo = nota['consejo'] ?? '';

    return Scaffold(
      // Color de fondo principal de la pantalla
      backgroundColor: const Color(0xFF3B3B3B),

      // Barra de navegación superior
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        title: Text(
          'Detalle de nota',
          style: GoogleFonts.poppins(color: Colors.black),
        ),
        // Color de los íconos (flecha de retroceso)
        iconTheme: const IconThemeData(color: Colors.black87),
      ),

      // Contenido principal de la pantalla
      body: SafeArea(
        child: Stack(
          children: [
            // Imagen de fondo que ocupa toda la pantalla
            Positioned.fill(
              child: Image.asset(
                'assets/bg_diario.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // Contenedor principal con padding para separar del borde de la pantalla
            Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sección: Texto de la nota
                    Text(
                      'Tu entrada:',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tarjeta que muestra el texto de la nota
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF575757).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        texto,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Sección: Consejo generado por la IA
                    Text(
                      'Consejo generado por la IA:',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tarjeta que muestra el consejo
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        consejo,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
