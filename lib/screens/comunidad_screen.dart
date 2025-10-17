import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

/// @class ComunidadScreen
/// Pantalla de la comunidad donde los usuarios pueden publicar consejos, 
/// ver publicaciones de otros y reaccionar con "likes".
///
/// Funcionalidades principales:
/// - Publicar mensajes de manera anónima o con nombre de usuario.
/// - Mostrar todas las publicaciones ordenadas por fecha (más recientes primero).
/// - Dar "like" a publicaciones y ver el conteo de likes.
/// - Editar y eliminar publicaciones propias.
/// - Interfaz amigable con fondo y elementos visuales atractivos.
class ComunidadScreen extends StatefulWidget {
  const ComunidadScreen({super.key});

  @override
  State<ComunidadScreen> createState() => _ComunidadScreenState();
}

/// @class _ComunidadScreenState
/// Estado de `ComunidadScreen`.
///
/// Maneja:
/// - Control de entrada de texto.
/// - Publicación en Firestore de mensajes.
/// - Lectura en tiempo real de la colección `comunidad`.
/// - Likes y animaciones simples de interacción.
/// - Edición y eliminación de publicaciones propias.
class _ComunidadScreenState extends State<ComunidadScreen>
    with SingleTickerProviderStateMixin {
  /// Controlador del campo de texto para escribir publicaciones.
  final TextEditingController _controller = TextEditingController();

  /// UID del usuario autenticado actualmente.
  final currentUid = FirebaseAuth.instance.currentUser?.uid;

  /// Publica un mensaje en la colección `comunidad`.
  ///
  /// Flujo:
  /// 1. Obtiene el texto del controlador.
  /// 2. Valida que no esté vacío.
  /// 3. Obtiene el nombre de usuario del usuario actual; si no existe, se usa "Anónimo".
  /// 4. Guarda el mensaje en Firestore con UID, fecha, likes iniciales y nombre de usuario.
  /// 5. Limpia el campo de texto.
  Future<void> _publicarConsejo() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    final userDoc =
        await FirebaseFirestore.instance.collection('usuarios').doc(uid).get();
    String username = 'Anónimo';
    if (userDoc.exists && userDoc.data()?['username'] != null) {
      username = userDoc['username'];
    }

    await FirebaseFirestore.instance.collection('comunidad').add({
      'uid': uid,
      'mensaje': texto,
      'fecha': DateTime.now(),
      'likes': [],
      'username': username,
    });

    _controller.clear();
  }

  /// Retorna un `Stream` con las publicaciones de la comunidad,
  /// ordenadas de más recientes a más antiguas.
  Stream<QuerySnapshot> _obtenerConsejos() {
    return FirebaseFirestore.instance
        .collection('comunidad')
        .orderBy('fecha', descending: true)
        .snapshots();
  }

  /// Genera un color aleatorio para un avatar a partir del ID de la publicación.
  Color _getRandomColor(String id) {
    final colors = [
      const Color(0xFFA6D4CB),
      const Color(0xFF3B3B3B),
      const Color(0xFFF2F2F2),
      const Color(0xFFa0c4ff),
      const Color(0xFFffadad),
      const Color(0xFFffd6a5),
    ];
    final hash = id.codeUnits.reduce((a, b) => a + b);
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFA6D4CB),
        elevation: 0,
        title: Text(
          'Muro de Todos',
          style: GoogleFonts.poppins(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            // Lista de publicaciones
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _obtenerConsejos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final publicaciones = snapshot.data?.docs ?? [];

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: publicaciones.length,
                    itemBuilder: (context, index) {
                      final pub = publicaciones[index];
                      final data = pub.data() as Map<String, dynamic>;
                      final fecha = (data['fecha'] as Timestamp).toDate();
                      final mensaje = data['mensaje'] ?? '';
                      final username = data['username'] ?? 'Anónimo';
                      final List<dynamic> likes = data['likes'] ?? [];
                      final bool yaDioLike = likes.contains(currentUid);
                      final bool esPropio = data['uid'] == currentUid;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.95),
                              Colors.white.withOpacity(0.9)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Encabezado de publicación: avatar, usuario y fecha
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: _getRandomColor(pub.id),
                                  child: const Icon(Icons.person,
                                      color: Colors.white),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  username,
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14),
                                ),
                                const Spacer(),
                                Text(
                                  '${fecha.day}/${fecha.month}/${fecha.year}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Mensaje de la publicación
                            Text(
                              mensaje,
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: Colors.black87),
                            ),
                            const SizedBox(height: 12),
                            // Sección de interacciones: likes, editar y eliminar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Likes
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        final docRef = pub.reference;
                                        if (currentUid != null) {
                                          if (yaDioLike) {
                                            await docRef.update({
                                              'likes':
                                                  FieldValue.arrayRemove([currentUid])
                                            });
                                          } else {
                                            await docRef.update({
                                              'likes':
                                                  FieldValue.arrayUnion([currentUid])
                                            });
                                          }
                                          setState(() {});
                                        }
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: yaDioLike
                                              ? Colors.pink.withOpacity(0.2)
                                              : Colors.grey.withOpacity(0.1),
                                        ),
                                        child: Icon(
                                          yaDioLike
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: yaDioLike ? Colors.pink : Colors.grey,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('${likes.length}',
                                        style: GoogleFonts.poppins(fontSize: 12)),
                                  ],
                                ),
                                // Botones para editar o eliminar si es propia
                                if (esPropio)
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () async {
                                          final nuevoTexto =
                                              await showDialog<String>(
                                            context: context,
                                            builder: (context) {
                                              final controller =
                                                  TextEditingController(text: mensaje);
                                              return AlertDialog(
                                                title:
                                                    const Text('Editar publicación'),
                                                content: TextField(
                                                  controller: controller,
                                                  maxLines: 3,
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text('Cancelar'),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () => Navigator.pop(
                                                        context, controller.text),
                                                    child: const Text('Guardar'),
                                                    style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            const Color(0xFFA6D4CB)),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                          if (nuevoTexto != null &&
                                              nuevoTexto.trim().isNotEmpty) {
                                            await pub.reference
                                                .update({'mensaje': nuevoTexto.trim()});
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 18),
                                        onPressed: () async {
                                          final confirmar = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title:
                                                  const Text('Eliminar publicación'),
                                              content: const Text(
                                                  '¿Estás seguro de que deseas eliminarla?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context, false),
                                                  child: const Text('Cancelar'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context, true),
                                                  child: const Text('Eliminar'),
                                                  style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          Colors.redAccent),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirmar == true) {
                                            await pub.reference.delete();
                                          }
                                        },
                                      ),
                                    ],
                                  )
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // Campo para escribir nueva publicación
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText:
                              'Comparte algo que pueda ayudar a los demás...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: const Color(0xFFA6D4CB),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _publicarConsejo,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
