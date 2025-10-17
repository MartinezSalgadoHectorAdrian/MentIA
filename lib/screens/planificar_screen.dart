import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore para guardar tareas
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Auth para identificar usuario
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Fuentes personalizadas
import 'package:intl/intl.dart'; // Formato de fechas y horas
import 'package:shared_preferences/shared_preferences.dart'; // Guardar gratitud localmente

/// Pantalla para planificar el día del usuario.
/// Permite registrar gratitud diaria, agregar, editar, eliminar y marcar tareas como completadas.
class PlanificarScreen extends StatefulWidget {
  const PlanificarScreen({super.key});

  @override
  State<PlanificarScreen> createState() => _PlanificarScreenState();
}

class _PlanificarScreenState extends State<PlanificarScreen> {
  /// Fecha seleccionada en el calendario horizontal.
  DateTime _selectedDate = DateTime.now();

  /// Controlador de texto para la gratitud del día.
  final TextEditingController gratitudController = TextEditingController();

  /// Texto de gratitud cargado o ingresado.
  String gratitudTexto = '';

  /// Fecha y hora en que se guardó la gratitud.
  DateTime? _gratitudGuardada;

  /// UID del usuario autenticado.
  String? uid;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    uid = user?.uid;
    _cargarGratitud(); // Cargar gratitud previa si existe
  }

  /// Carga la gratitud previamente guardada usando SharedPreferences
  /// Solo la muestra si no ha pasado más de 12 horas.
  Future<void> _cargarGratitud() async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString('gratitudTexto_$uid') ?? '';
    final tiempo = prefs.getInt('gratitudTimestamp_$uid');

    if (tiempo != null) {
      final fecha = DateTime.fromMillisecondsSinceEpoch(tiempo);
      if (DateTime.now().difference(fecha).inHours < 12) {
        setState(() {
          gratitudTexto = texto;
          _gratitudGuardada = fecha;
        });
      }
    }
  }

  /// Guarda la gratitud en SharedPreferences y actualiza la UI.
  Future<void> _guardarGratitud() async {
    if (uid == null) return;
    final texto = gratitudController.text.trim();
    final ahora = DateTime.now();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gratitudTexto_$uid', texto);
    await prefs.setInt('gratitudTimestamp_$uid', ahora.millisecondsSinceEpoch);

    setState(() {
      gratitudTexto = texto;
      _gratitudGuardada = ahora;
      gratitudController.clear();
    });
  }

  /// Comprueba si la gratitud anterior ha expirado (más de 12 horas).
  bool _gratitudExpirada() {
    if (_gratitudGuardada == null) return true;
    return DateTime.now().difference(_gratitudGuardada!).inHours >= 12;
  }

  /// Abre un diálogo para agregar una nueva tarea.
  /// Permite ingresar título, descripción y hora.
  Future<void> _agregarTarea(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final TextEditingController tituloCtrl = TextEditingController();
    final TextEditingController descripcionCtrl = TextEditingController();

    // Selección de hora
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (hora == null) return;

    // Diálogo para título y descripción
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Agregar tarea", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 10),
            TextField(controller: descripcionCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final DateTime fullDateTime = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                hora.hour,
                hora.minute,
              );

              // Guardar en Firestore
              await FirebaseFirestore.instance.collection('tareas').add({
                'uid': user?.uid,
                'fecha': fullDateTime,
                'titulo': tituloCtrl.text.trim(),
                'descripcion': descripcionCtrl.text.trim(),
                'completada': false,
              });

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  /// Obtiene un Stream de tareas para la fecha seleccionada
  /// Solo de este usuario, ordenadas por hora.
  Stream<QuerySnapshot> _obtenerTareas() {
    final user = FirebaseAuth.instance.currentUser;
    final DateTime start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final DateTime end = start.add(const Duration(days: 1));

    return FirebaseFirestore.instance
        .collection('tareas')
        .where('uid', isEqualTo: user?.uid)
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('fecha', isLessThan: Timestamp.fromDate(end))
        .orderBy('fecha')
        .snapshots();
  }

  /// Edita el título y descripción de una tarea existente.
  void _editarTarea(DocumentSnapshot tarea) async {
    final TextEditingController tituloCtrl = TextEditingController(text: tarea['titulo']);
    final TextEditingController descripcionCtrl = TextEditingController(text: tarea['descripcion']);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Editar tarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 10),
            TextField(controller: descripcionCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await tarea.reference.update({
                'titulo': tituloCtrl.text.trim(),
                'descripcion': descripcionCtrl.text.trim(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  /// Elimina una tarea de Firestore.
  void _eliminarTarea(DocumentSnapshot tarea) async {
    await tarea.reference.delete();
  }

  /// Alterna el estado de completada de una tarea.
  void _alternarEstado(DocumentSnapshot tarea) async {
    await tarea.reference.update({
      'completada': !(tarea['completada'] ?? false),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFA6D4CB),
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            Text('Planifica tu día', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => _agregarTarea(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Sección de gratitud
            if (gratitudTexto.isEmpty || _gratitudExpirada())
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: gratitudController,
                          decoration: const InputDecoration(
                            hintText: 'Hoy estoy agradecido por...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_circle, color: Color(0xFFA6D4CB)),
                        onPressed: _guardarGratitud,
                      ),
                    ],
                  ),
                ),
              ),
            if (gratitudTexto.isNotEmpty && !_gratitudExpirada())
              Card(
                color: const Color(0xFF3B3B3B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Text("🙏 ", style: TextStyle(fontSize: 18)),
                      Expanded(
                        child: Text(
                          gratitudTexto,
                          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 15),

            // Frase motivacional
            Text(
              '"La mejor forma de predecir el futuro es creándolo"',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black54),
            ),

            const SizedBox(height: 15),

            // Selector horizontal de fechas
            _buildFechas(),

            const SizedBox(height: 10),

            // Lista de tareas
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _obtenerTareas(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final tareas = snapshot.data?.docs ?? [];

                  if (tareas.isEmpty) {
                    return Center(
                      child: Text('No hay tareas para esta fecha.', style: GoogleFonts.poppins()),
                    );
                  }

                  return ListView.builder(
                    itemCount: tareas.length,
                    itemBuilder: (context, index) {
                      final tarea = tareas[index];
                      final DateTime hora = (tarea['fecha'] as Timestamp).toDate();

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Text(DateFormat.jm().format(hora),
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54)),
                          title: Text(tarea['titulo'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                          subtitle: Text(tarea['descripcion'], style: GoogleFonts.poppins(fontSize: 13)),
                          tileColor: tarea['completada'] ? const Color(0xFFE0F7E9) : Colors.white,
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              IconButton(
                                icon: Icon(
                                  tarea['completada'] ? Icons.check_box : Icons.check_box_outline_blank,
                                  color: Colors.green,
                                ),
                                onPressed: () => _alternarEstado(tarea),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _editarTarea(tarea),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18),
                                onPressed: () => _eliminarTarea(tarea),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Widget que construye el selector horizontal de fechas.
  Widget _buildFechas() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index - 2));
          final isSelected = _selectedDate.day == date.day && _selectedDate.month == date.month;

          return GestureDetector(
            onTap: () => setState(() {
              _selectedDate = date;
            }),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFA6D4CB) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    )
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(DateFormat.E().format(date),
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.d().format(date),
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
