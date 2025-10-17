//Cabe recalcar que en un principio se usaria este modelo de analisis el cual se me hizo inutil y nada practico por lo que se cambio a uno mas optimizado y real pero aun asi lo deje en la carpeta de codigos como recuerdo

import 'dart:convert';
import 'package:http/http.dart' as http;

/// Función que analiza el sentimiento de un texto en español.
///
/// Utiliza la API de RapidAPI para análisis de sentimientos.
/// Retorna un mensaje motivacional basado en el resultado del análisis.
///
/// Parámetros:
/// - [texto]: String que contiene el texto a analizar.
///
/// Retorna:
/// - Un [Future<String>] con un mensaje según el sentimiento detectado.
Future<String> analizarSentimiento(String texto) async {
  // URL de la API de análisis de sentimientos
  final url = Uri.parse(
      "https://sentiment-analysis.p.rapidapi.com/sentiment-2.1");

  // Realiza la solicitud POST a la API
  final response = await http.post(
    url,
    headers: {
      'content-type': 'application/x-www-form-urlencoded', // Tipo de contenido
      'X-RapidAPI-Key':
          '15c63abe00msh2685c8a43b2a648p12fcafjsn193a39adf86b', // Clave de API
      'X-RapidAPI-Host': 'sentiment-analysis.p.rapidapi.com',
    },
    body: {
      'lang': 'es', // Idioma del texto
      'txt': texto, // Texto a analizar
    },
  );

  // Si la solicitud fue exitosa (código 200)
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body); // Parsear respuesta JSON
    final scoreTag = data['score_tag']; // Etiqueta de sentimiento

    // Devuelve un mensaje según el resultado del análisis
    switch (scoreTag) {
      case 'P+':
        return "¡Genial! Sigue así 💪"; // Muy positivo
      case 'P':
        return "Vas bien, mantén la actitud positiva 🌟"; // Positivo
      case 'NEU':
        return "Reflexiona y tómate tu tiempo 🧘"; // Neutral
      case 'N':
        return "Ánimo, todo mejora con el tiempo 🌈"; // Negativo
      case 'N+':
        return "Busca apoyo, hablar ayuda 💬"; // Muy negativo
      default:
        return "Gracias por compartir. Cuídate 🫶"; // Otro caso
    }
  } else {
    // Error en la solicitud
    return "No se pudo analizar el texto 😢";
  }
}
