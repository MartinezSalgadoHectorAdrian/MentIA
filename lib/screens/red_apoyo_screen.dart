import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'mapa_centros_screen.dart';

/// Pantalla **Red de Apoyo**
///
/// Esta pantalla permite al usuario agregar contactos personales o acceder
/// a un mapa con centros de apoyo cercanos. Los contactos se guardan en
/// Firebase Firestore asociados al usuario actual.
class RedApoyoScreen extends StatefulWidget {
  const RedApoyoScreen({super.key});

  @override
  State<RedApoyoScreen> createState() => _RedApoyoScreenState();
}

class _RedApoyoScreenState extends State<RedApoyoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
    // Controlador para las pestañas de “Contactos” y “Centros”
    _tabController = TabController(length: 2, vsync: this);
  }

  /// Muestra un cuadro de diálogo para agregar un contacto a la red de apoyo.
  Future<void> _agregarContacto(BuildContext context) async {
    final nombreCtrl = TextEditingController();
    final descripcionCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Agregar contacto',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(
                controller: descripcionCtrl,
                decoration: const InputDecoration(labelText: 'Descripción')),
            TextField(
                controller: telefonoCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Teléfono')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Guardar contacto en Firestore
              await FirebaseFirestore.instance.collection('red_apoyo').add({
                'uid': FirebaseAuth.instance.currentUser?.uid,
                'nombre': nombreCtrl.text.trim(),
                'descripcion': descripcionCtrl.text.trim(),
                'telefono': telefonoCtrl.text.trim(),
                'tipo': 'contacto',
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          )
        ],
      ),
    );
  }

  /// Obtiene un flujo de contactos desde Firestore filtrado por tipo ("contacto" o "centro").
  Stream<QuerySnapshot> _obtenerContactos(String tipo) {
    return FirebaseFirestore.instance
        .collection('red_apoyo')
        .where('uid', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
        .where('tipo', isEqualTo: tipo)
        .snapshots();
  }

  /// Construye una tarjeta visual para mostrar los datos de un contacto.
  Widget _buildTarjetaContacto(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          // Cabecera con nombre y descripción
          ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFA6D4CB),
              child: const Icon(Icons.person, color: Colors.white),
            ),
            title: Text(data['nombre'],
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            subtitle:
                Text(data['descripcion'], style: GoogleFonts.poppins(fontSize: 13)),
          ),
          // Etiquetas decorativas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              spacing: 8,
              children: [
                _buildTag('Apoyo emocional', Colors.green.shade100),
                _buildTag('Confianza', Colors.orange.shade100),
              ],
            ),
          ),
          // Pie con número telefónico y botón para llamar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF3B3B3B),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(data['telefono'],
                    style: GoogleFonts.poppins(color: Colors.white)),
                IconButton(
                  icon: const Icon(Icons.call, color: Colors.white),
                  onPressed: () async {
                    // Intentar realizar una llamada al número guardado
                    final url = Uri.parse('tel:${data['telefono']}');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  /// Crea una pequeña etiqueta de color (tag) para los contactos.
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 12)),
    );
  }

  /// Construye la vista principal de los contactos o centros de apoyo.
  Widget _buildContactosView(String tipo) {
    if (tipo == 'centro') {
      // Si es “centro”, muestra botón que lleva al mapa
      return Center(
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MapaCentrosScreen()));
          },
          icon: const Icon(Icons.map),
          label: Text('Ver centros en el mapa', style: GoogleFonts.poppins()),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA6D4CB),
            foregroundColor: Colors.black,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
      );
    }

    // Si es tipo “contacto”, mostrar la lista desde Firestore
    return StreamBuilder(
      stream: _obtenerContactos(tipo),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Text('No hay contactos aún.',
                style: GoogleFonts.poppins(fontSize: 14)),
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: docs.map(_buildTarjetaContacto).toList(),
        );
      },
    );
  }

  /// Construye un ítem del menú inferior de navegación.
  Widget _buildNavItem(
      IconData icon, String label, int index, BuildContext context) {
    final isSelected = index == _selectedIndex;
    return GestureDetector(
      onTap: () {
        // Controla la navegación entre pantallas
        if (index == 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (index == 2) {
          Navigator.pushNamed(context, '/comunidad');
        } else {
          setState(() => _selectedIndex = index);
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
            child: Icon(icon,
                color:
                    isSelected ? const Color(0xFFA6D4CB) : Colors.white),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color:
                      isSelected ? const Color(0xFFA6D4CB) : Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        elevation: 0,
        title: Text('Red de Apoyo',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // Botón para agregar un nuevo contacto
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _agregarContacto(context),
          )
        ],
      ),
      body: Column(
        children: [
          // Frase inspiradora
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            child: Text(
              '"Siempre hay alguien dispuesto a escucharte."',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ),
          // Barra de pestañas
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF3B3B3B),
              borderRadius: BorderRadius.circular(30),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFFA6D4CB),
                borderRadius: BorderRadius.circular(30),
              ),
              labelColor: Colors.black,
              unselectedLabelColor: Colors.white,
              tabs: const [
                Tab(text: 'Contactos'),
                Tab(text: 'Centros'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Contenido de las pestañas
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildContactosView('contacto'),
                _buildContactosView('centro'),
              ],
            ),
          ),
        ],
      ),
      // Barra de navegación inferior
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3B3B3B),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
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
