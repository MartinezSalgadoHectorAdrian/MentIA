import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Pantalla que muestra la evolución emocional del usuario mediante un gráfico de barras.
/// Los datos se obtienen desde la colección 'emociones' en Firebase Firestore.
/// Cada emoción está representada por un emoji y tiene un valor de 0 a 4:
/// 0 = 😡, 1 = 😟, 2 = 😐, 3 = 🙂, 4 = 😄
class GraficaEmocionalScreen extends StatefulWidget {
  const GraficaEmocionalScreen({super.key});

  @override
  State<GraficaEmocionalScreen> createState() => _GraficaEmocionalScreenState();
}

class _GraficaEmocionalScreenState extends State<GraficaEmocionalScreen> {
  /// UID del usuario autenticado actualmente
  final uid = FirebaseAuth.instance.currentUser?.uid;

  /// Lista de emojis que representan las emociones
  final List<String> _emojis = ['😡', '😟', '😐', '🙂', '😄'];

  /// Colores asociados a cada emoción
  final Map<int, Color> _emojiColors = {
    0: Colors.redAccent.withOpacity(0.7),
    1: Colors.deepOrange.withOpacity(0.7),
    2: Colors.grey.withOpacity(0.7),
    3: Colors.lightGreen.withOpacity(0.7),
    4: Colors.lightBlueAccent.withOpacity(0.7),
  };

  @override
  void initState() {
    super.initState();
    // Inicializa la localización en español para el formateo de fechas
    initializeDateFormatting('es', null);
  }

  /// Compara dos fechas ignorando la hora
  bool _mismaFecha(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Obtiene los datos de emociones desde Firestore
  /// Agrupa las emociones por día y calcula el promedio
  Future<List<_DatosDia>> _obtenerDatos() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('emociones')
        .where('uid', isEqualTo: uid)
        .orderBy('fecha')
        .get();

    // Mapa que agrupa emociones por día
    final Map<DateTime, List<int>> mapaPorDia = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final fecha = (data['fecha'] as Timestamp).toDate();
      final dia = DateTime(fecha.year, fecha.month, fecha.day); // Normaliza la fecha
      final indice = _emojiAIndice(data['emoji']);

      if (indice != null) {
        mapaPorDia.putIfAbsent(dia, () => []);
        mapaPorDia[dia]!.add(indice);
      }
    }

    // Convierte el mapa en una lista de _DatosDia con promedio calculado
    final List<_DatosDia> lista = [];
    mapaPorDia.forEach((dia, valores) {
      final promedio = valores.reduce((a, b) => a + b) / valores.length;
      lista.add(_DatosDia(dia, promedio, valores));
    });

    return lista;
  }

  /// Convierte un emoji en su índice correspondiente
  int? _emojiAIndice(String? emoji) {
    return emoji != null ? _emojis.indexOf(emoji) : null;
  }

  /// Devuelve un mensaje motivacional según el índice predominante
  String _mensajePorIndice(int indice) {
    switch (indice) {
      case 0:
        return "Todo va a mejorar. Tómalo con calma.";
      case 1:
        return "Habla con alguien en quien confíes.";
      case 2:
        return "Un día neutro también cuenta.";
      case 3:
        return "¡Sigue así! Estás en el camino correcto.";
      case 4:
        return "¡Sigue sonriendo! Comparte tu felicidad.";
      default:
        return "Sigue expresando cómo te sientes.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3B3B3B),
      appBar: AppBar(
        title: const Text('Gráfica Emocional'),
        backgroundColor: const Color(0xFFA6D4CB),
      ),
      body: FutureBuilder<List<_DatosDia>>(
        future: _obtenerDatos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Muestra un indicador de carga mientras se obtienen los datos
            return const Center(child: CircularProgressIndicator());
          }

          final datos = snapshot.data ?? [];

          if (datos.isEmpty) {
            // Muestra mensaje si no hay datos
            return const Center(
              child: Text('Sin datos para mostrar.',
                  style: TextStyle(color: Colors.white70)),
            );
          }

          // Datos del día actual
          final hoy = DateTime.now();
          final hoyDatos = datos.firstWhere(
            (d) => _mismaFecha(d.fecha, hoy),
            orElse: () => _DatosDia(hoy, 0.0, []),
          );

          // Conteo de cada emoción hoy
          final Map<int, int> conteoHoy = {for (var i = 0; i < _emojis.length; i++) i: 0};
          for (var val in hoyDatos.valores) {
            conteoHoy[val] = conteoHoy[val]! + 1;
          }

          final totalHoy = hoyDatos.valores.length;
          final indicePredominante =
              conteoHoy.entries.reduce((a, b) => a.value > b.value ? a : b).key;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Frase motivacional general
                Text(
                  '"No cuentes los días, haz que los días cuenten."',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),

                // Gráfico de barras de la evolución emocional
                AspectRatio(
                  aspectRatio: 1.5,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, _) {
                              if (value.toInt() < datos.length) {
                                final fecha = datos[value.toInt()].fecha;
                                return Transform.rotate(
                                  angle: -0.5,
                                  child: Text(
                                    DateFormat('EEE dd/MM', 'es').format(fecha),
                                    style:
                                        const TextStyle(fontSize: 10, color: Colors.white70),
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: true, interval: 1),
                        ),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: datos.asMap().entries.map((entry) {
                        final i = entry.key;
                        final d = entry.value;
                        final color = _emojiColors[d.promedio.round()] ?? Colors.grey.withOpacity(0.7);
                        return BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: d.promedio,
                            color: color,
                            width: 20,
                            borderRadius: BorderRadius.circular(4),
                          )
                        ]);
                      }).toList(),
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        getDrawingHorizontalLine: (y) => FlLine(
                          color: Colors.white12,
                          strokeWidth: 1,
                        ),
                      ),
                      maxY: 4,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Información de emociones del día actual
                Text(
                  'Hoy: ${DateFormat('EEEE dd/MM', 'es').format(hoy)}',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Column(
                  children: conteoHoy.entries.map((e) {
                    final porcentaje =
                        totalHoy > 0 ? (e.value / totalHoy * 100).toStringAsFixed(1) : '0';
                    return Text(
                      '${_emojis[e.key]}: $porcentaje%',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Mensaje motivacional según la emoción predominante
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Text(
                    _mensajePorIndice(indicePredominante),
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Modelo que representa los datos de un día específico
/// - fecha: día de la entrada
/// - promedio: promedio de emociones registradas en el día
/// - valores: lista de índices de emociones registradas
class _DatosDia {
  final DateTime fecha;
  final double promedio;
  final List<int> valores;

  _DatosDia(this.fecha, this.promedio, this.valores);
}
