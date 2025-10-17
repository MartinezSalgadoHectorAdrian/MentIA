import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pantalla que permite al usuario gestionar sus materias escolares.
/// 
/// Funcionalidades principales:
/// - Agregar nuevas materias con nombre, día de la semana y hora.
/// - Visualizar materias organizadas por día de la semana.
/// - Eliminar materias existentes.
/// 
/// Los datos se almacenan en Firebase Firestore y se asocian al usuario autenticado.
class GestionarMateriasScreen extends StatefulWidget {
  const GestionarMateriasScreen({super.key});

  @override
  State<GestionarMateriasScreen> createState() => _GestionarMateriasScreenState();
}

class _GestionarMateriasScreenState extends State<GestionarMateriasScreen> {
  /// Usuario actualmente autenticado.
  final user = FirebaseAuth.instance.currentUser;

  /// Muestra un diálogo para agregar una nueva materia.
  /// 
  /// Permite al usuario:
  /// - Ingresar el nombre de la materia.
  /// - Seleccionar el día de la semana.
  /// - Seleccionar la hora.
  /// 
  /// Una vez completado, se guarda la materia en Firestore.
  Future<void> _agregarMateria(BuildContext context) async {
    final TextEditingController nombreCtrl = TextEditingController();
    String diaSeleccionado = 'Lunes';
    TimeOfDay horaSeleccionada = TimeOfDay.now();

    // Selector de hora
    final hora = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (hora != null) horaSeleccionada = hora;

    // Diálogo de ingreso de materia
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Agregar materia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Campo de texto para nombre de materia
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
            const SizedBox(height: 12),
            // Selector de día de la semana
            DropdownButtonFormField<String>(
              value: diaSeleccionado,
              items: ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'].map((dia) {
                return DropdownMenuItem(value: dia, child: Text(dia));
              }).toList(),
              onChanged: (valor) {
                if (valor != null) diaSeleccionado = valor;
              },
              decoration: const InputDecoration(labelText: 'Día'),
            ),
          ],
        ),
        actions: [
          // Botón para guardar la materia
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('materias').add({
                'uid': user?.uid,
                'nombre': nombreCtrl.text.trim(),
                'dia': diaSeleccionado,
                'diaNumero': ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'].indexOf(diaSeleccionado),
                'hora': '${horaSeleccionada.hour}:${horaSeleccionada.minute.toString().padLeft(2, '0')}',
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  /// Obtiene un stream de materias del usuario actual desde Firestore.
  /// 
  /// Las materias se ordenan por el número de día de la semana (Lunes=0, ..., Viernes=4)
  Stream<QuerySnapshot> _obtenerMaterias() {
    return FirebaseFirestore.instance
        .collection('materias')
        .where('uid', isEqualTo: user?.uid)
        .orderBy('diaNumero')
        .snapshots();
  }

  /// Elimina una materia de Firestore.
  /// 
  /// [doc] Documento de Firestore correspondiente a la materia a eliminar.
  void _eliminarMateria(DocumentSnapshot doc) async {
    await doc.reference.delete();
  }

  @override
  Widget build(BuildContext context) {
    final diasSemana = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        elevation: 0,
        title: Text('Gestionar Materias', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          // Botón para abrir el diálogo de agregar materia
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => _agregarMateria(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _obtenerMaterias(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Muestra un indicador de carga mientras se obtienen los datos
            return const Center(child: CircularProgressIndicator());
          }

          final materias = snapshot.data?.docs ?? [];

          if (materias.isEmpty) {
            // Mensaje si no hay materias registradas
            return Center(
              child: Text('No has agregado materias aún.', style: GoogleFonts.poppins(fontSize: 16)),
            );
          }

          // Agrupa las materias por día de la semana
          final Map<String, List<DocumentSnapshot>> materiasPorDia = {for (var dia in diasSemana) dia: []};
          for (var doc in materias) materiasPorDia[doc['dia']]?.add(doc);

          // Lista de materias organizadas por día
          return ListView(
            padding: const EdgeInsets.all(12),
            children: diasSemana.map((dia) {
              final diaMaterias = materiasPorDia[dia]!;
              if (diaMaterias.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título del día
                  Text(dia, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 8),
                  // Lista de materias del día
                  ...diaMaterias.map((materia) {
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(materia['nombre'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                        subtitle: Text(materia['hora'], style: GoogleFonts.poppins(color: Colors.black54)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _eliminarMateria(materia),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
