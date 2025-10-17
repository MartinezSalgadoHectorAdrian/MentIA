// Archivo: mapa_centros_screen.dart
// Descripción: Pantalla que muestra un mapa interactivo con centros de ayuda psicológica en Durango.
//              Permite obtener la ubicación del usuario y centrar el mapa en ella. 
//              Incluye markers de los centros y una lista horizontal para navegar entre ellos.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class MapaCentrosScreen extends StatefulWidget {
  const MapaCentrosScreen({super.key});

  @override
  State<MapaCentrosScreen> createState() => _MapaCentrosScreenState();
}

class _MapaCentrosScreenState extends State<MapaCentrosScreen> {
  // Controlador del mapa para manejar movimiento y zoom programáticamente
  final MapController _mapController = MapController();

  // Centro inicial del mapa (Durango)
  LatLng _centroMapa = const LatLng(24.0277, -104.6532);

  // Estado de carga para mostrar indicador mientras se obtiene la ubicación
  bool _cargando = true;

  // API Key de MapTiler
  final String maptilerApiKey = "zw6GtyVAf4QAYABL5YJh";

  // Lista de centros de ayuda con información básica
  final List<Map<String, dynamic>> centros = [
    {
      'nombre': 'Centro de Atención Psicológica Durango',
      'lat': 24.0311,
      'lng': -104.6525,
      'direccion': 'Av. 20 de Noviembre 1000, Durango, Dgo.',
      'telefono': '618 123 4567',
    },
    {
      'nombre': 'Clínica Psicológica Universitaria Durango',
      'lat': 24.0280,
      'lng': -104.6570,
      'direccion': 'Calle Victoria 120, Durango, Dgo.',
      'telefono': '618 234 5678',
    },
    {
      'nombre': 'DIF Municipal Durango - Atención Psicológica',
      'lat': 24.0250,
      'lng': -104.6500,
      'direccion': 'Av. Universidad 500, Durango, Dgo.',
      'telefono': '618 345 6789',
    },
    {
      'nombre': 'Centro de Rehabilitación Especial Durango',
      'lat': 24.0200,
      'lng': -104.6400,
      'direccion': 'Carretera a Gómez Palacio Km.5, Durango, Dgo.',
      'telefono': '618 456 7890',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initUbicacion(); // Inicializar la ubicación al cargar la pantalla
  }

  /// Solicita permisos y obtiene la ubicación actual del usuario
  Future<void> _initUbicacion() async {
    final permiso = await Permission.locationWhenInUse.request();

    if (permiso.isGranted) {
      try {
        final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        setState(() {
          _centroMapa = LatLng(pos.latitude, pos.longitude);
          _cargando = false;
        });

        // Centrar el mapa en la ubicación del usuario
        _mapController.move(_centroMapa, 13);
      } catch (e) {
        print("Error al obtener ubicación: $e");
        setState(() => _cargando = false);
      }
    } else {
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permiso de ubicación denegado.')),
      );
    }
  }

  /// Centra el mapa en la ubicación actual del usuario al presionar el botón
  Future<void> _centrarEnUbicacion() async {
    final permiso = await Permission.locationWhenInUse.request();

    if (permiso.isGranted) {
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      final nuevaUbicacion = LatLng(pos.latitude, pos.longitude);
      _mapController.move(nuevaUbicacion, 13);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permiso de ubicación denegado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Centros de Ayuda en Durango',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFA6D4CB),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFA6D4CB),
        onPressed: _centrarEnUbicacion,
        child: const Icon(Icons.my_location, color: Colors.black),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator()) // Indicador de carga
          : SafeArea(
              child: Column(
                children: [
                  // Mapa principal
                  Expanded(
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        center: _centroMapa,
                        zoom: 13,
                        interactiveFlags: InteractiveFlag.all,
                      ),
                      children: [
                        // Capa de tiles (mapa base)
                        TileLayer(
                          urlTemplate:
                              "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=$maptilerApiKey",
                          userAgentPackageName: "com.tuempresa.mentia",
                        ),
                        // Marcadores de los centros de ayuda
                        MarkerLayer(
                          markers: centros.map((centro) {
                            return Marker(
                              point: LatLng(centro['lat'], centro['lng']),
                              width: 36,
                              height: 36,
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 36,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Lista horizontal de los centros
                  SizedBox(
                    height: 130,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: centros.length,
                      itemBuilder: (context, index) {
                        final centro = centros[index];

                        return GestureDetector(
                          onTap: () {
                            // Centra el mapa en el centro seleccionado
                            _mapController.move(
                                LatLng(centro['lat'], centro['lng']), 15);
                          },
                          child: Card(
                            margin: const EdgeInsets.all(8),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    centro['nombre'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(centro['direccion']),
                                  Text('Tel: ${centro['telefono']}'),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
