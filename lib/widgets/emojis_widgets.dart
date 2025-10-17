import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmojisWidget extends StatefulWidget {
  const EmojisWidget({super.key});

  @override
  State<EmojisWidget> createState() => _EmojisWidgetState();
}

class _EmojisWidgetState extends State<EmojisWidget> {
  int? _emojiSeleccionado;
  final List<String> _emojis = ['😡', '😟', '😐', '🙂', '😄'];

  final Map<int, String> _mensajesPorEmoji = {
    0: 'Respira hondo, lo superarás.',
    1: 'Habla con alguien, no estás solo.',
    2: 'Un día normal también cuenta.',
    3: '¡Qué bien! Sigue así.',
    4: '¡Excelente! Comparte tu alegría.',
  };

  @override
  void initState() {
    super.initState();
    _cargarEstadoEmocional();
  }

Future<void> _guardarEstadoEmocional(int index) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
await FirebaseFirestore.instance
    .collection('emociones')
    .add({ // <- usa add, no set con el uid como ID
  'uid': user.uid,
  'emoji': _emojis[index],
  'indice': index,
  'fecha': DateTime.now(),
});

  }
}


  Future<void> _cargarEstadoEmocional() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('emociones')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data()?['indice'] != null) {
        setState(() {
          _emojiSeleccionado = doc.data()?['indice'];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cómo realmente te sientes hoy?',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF3B3B3B),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(_emojis.length, (index) {
            final isSelected = _emojiSeleccionado == index;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _emojiSeleccionado = index;
                    });
                    _guardarEstadoEmocional(index);
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: isSelected ? 6 : 2,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor:
                        isSelected ? Colors.white : const Color(0xFF3B3B3B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF3B3B3B)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    _emojis[index],
                    style: TextStyle(
                      fontSize: 24,
                      color: isSelected
                          ? const Color(0xFF3B3B3B)
                          : Colors.black87,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        if (_emojiSeleccionado != null)
          Text(
            _mensajesPorEmoji[_emojiSeleccionado!] ?? '',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: const Color(0xFF3B3B3B),
            ),
          ),
      ],
    );
  }
}