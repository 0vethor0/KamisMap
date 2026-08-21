import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart' as vmt;
import 'package:vector_map_tiles_pmtiles/vector_map_tiles_pmtiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as renderer;
import '../models/punto_inspeccion.dart';
import '../data/ruta_aristides.dart';
import '../services/location_service.dart';
import '../database/database_helper.dart';
import 'formulario_screen.dart';

class MapaScreen extends StatefulWidget {
  final List<PuntoInspeccion> puntos;

  const MapaScreen({super.key, required this.puntos});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final MapController _mapController = MapController();
  List<PuntoInspeccion> _puntos = [];

  // Posición del usuario
  LatLng? _userLocation;
  StreamSubscription<Position>? _locationSubscription;
  bool _hasLocationPermission = false;

  // Mapa Vectorial Offline
  bool _mapInitialized = false;
  bool _mapInitError = false;
  PmTilesVectorTileProvider? _tileProvider;
  renderer.Theme? _mapTheme;

  @override
  void initState() {
    super.initState();
    _puntos = widget.puntos;
    _initLocationTracking();
    _loadFreshPuntos();
    _initMapOffline();
  }

  Future<void> _initMapOffline() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final localFile = File('${docDir.path}/san_pablo.pmtiles');

      // Copiar el archivo del mapa desde assets a documentos locales si no existe
      if (!await localFile.exists()) {
        final byteData = await rootBundle.load('assets/san_pablo.pmtiles');
        await localFile.create(recursive: true);
        await localFile.writeAsBytes(
          byteData.buffer.asUint8List(
            byteData.offsetInBytes,
            byteData.lengthInBytes,
          ),
        );
      }

      _tileProvider = await PmTilesVectorTileProvider.fromSource(
        localFile.path,
      );
      _mapTheme = renderer.ProvidedThemes.lightTheme();

      setState(() {
        _mapInitialized = true;
      });
    } catch (e) {
      debugPrint("Error al inicializar el mapa vectorial offline: $e");
      if (mounted) {
        setState(() => _mapInitError = true);
      }
    }
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // Carga el estado más reciente de la base de datos (por si volvió de editar)
  Future<void> _loadFreshPuntos() async {
    final fresh = await DatabaseHelper.instance.getMergedPuntos();
    if (mounted) {
      setState(() {
        _puntos = fresh;
      });
    }
  }

  // Inicializa el rastreo del GPS en tiempo real
  Future<void> _initLocationTracking() async {
    final hasPerm = await LocationService.requestLocationPermission();
    if (!mounted) return;
    setState(() {
      _hasLocationPermission = hasPerm;
    });

    if (hasPerm) {
      final current = await LocationService.getCurrentLocation();
      if (current != null && mounted) {
        setState(() {
          _userLocation = LatLng(current.latitude, current.longitude);
        });
      }

      _locationSubscription = LocationService.getLocationStream().listen(
        (Position position) {
          if (mounted) {
            setState(() {
              _userLocation = LatLng(position.latitude, position.longitude);
            });
          }
        },
        onError: (e) {
          debugPrint('Error en stream de localización: $e');
        },
      );
    }
  }

  // Centra el mapa en el usuario
  void _centerOnUser() {
    if (_userLocation != null) {
      _mapController.move(_userLocation!, 16.0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Obteniendo coordenadas GPS. Asegúrese de habilitar la ubicación.',
          ),
        ),
      );
    }
  }

  // Centra el mapa para mostrar toda la ruta
  void _centerOnRoute() {
    if (coordenadasRuta.isEmpty) return;

    double minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0;
    for (final coord in coordenadasRuta) {
      if (coord.latitude < minLat) minLat = coord.latitude;
      if (coord.latitude > maxLat) maxLat = coord.latitude;
      if (coord.longitude < minLon) minLon = coord.longitude;
      if (coord.longitude > maxLon) maxLon = coord.longitude;
    }

    final bounds = LatLngBounds(LatLng(minLat, minLon), LatLng(maxLat, maxLon));

    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50.0)),
    );
  }

  // Muestra panel de información emergente para el punto pulsado
  void _showPuntoInfoDialog(PuntoInspeccion punto) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151B2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final isDone = punto.estaInspeccionado;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    punto.id,
                    style: const TextStyle(
                      color: Color(0xFF00F2FE),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDone
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isDone ? 'Inspeccionado' : 'Pendiente',
                      style: TextStyle(
                        color: isDone ? Colors.green : Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                punto.nombre,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Coordenadas: Lat ${punto.lat.toStringAsFixed(6)}, Lon ${punto.lon.toStringAsFixed(6)}',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              if (isDone && punto.tecnicoResponsable != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Técnico: ${punto.tecnicoResponsable} (C.I: ${punto.cedula})',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  'Clasificación: ${punto.clasificacionFinal}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FormularioScreen(punto: punto),
                      ),
                    );
                    _loadFreshPuntos();
                  },
                  icon: const Icon(Icons.edit_note, color: Colors.black),
                  label: Text(
                    isDone ? 'Editar Inspección' : 'Iniciar Inspección',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00F2FE),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Marcadores de los 10 puntos de la ruta
    final List<Marker> markers = _puntos.map((punto) {
      final isDone = punto.estaInspeccionado;
      return Marker(
        point: LatLng(punto.lat, punto.lon),
        width: 120,
        height: 80,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () => _showPuntoInfoDialog(punto),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Círculo principal
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isDone
                      ? Colors.green.withValues(alpha: 0.9)
                      : const Color(0xFF151B2D).withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDone ? const Color(0xFF00F2FE) : Colors.white70,
                    width: 2.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    punto.orden.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              // Icono check si está completado
              if (isDone)
                const Positioned(
                  top: 20,
                  right: 42,
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFF00F2FE),
                    size: 13,
                  ),
                ),
              // Etiqueta de nombre abajo
              Positioned(
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151B2D).withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF00F2FE).withValues(alpha: 0.3),
                      width: 0.8,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    punto.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();

    // 2. Marcador del GPS del usuario
    if (_userLocation != null) {
      markers.add(
        Marker(
          point: _userLocation!,
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF00F2FE).withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF007AFF),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_mapInitError) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0E1A),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              const Text(
                'No se pudo cargar el mapa offline',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _mapInitError = false;
                    _mapInitialized = false;
                  });
                  _initMapOffline();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_mapInitialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0E1A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00F2FE)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151B2D),
        title: const Text('Ruta de Inspección Offline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out_map, color: Color(0xFF00F2FE)),
            tooltip: 'Ver Ruta Completa',
            onPressed: _centerOnRoute,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(puntosRuta.first.lat, puntosRuta.first.lon),
              initialZoom: 15.0,
              minZoom: 12.0,
              maxZoom: 18.0,
            ),
            children: [
              vmt.VectorTileLayer(
                theme: _mapTheme!,
                tileProviders: vmt.TileProviders({'protomaps': _tileProvider!}),
              ),

              PolylineLayer(
                polylines: [
                  Polyline(
                    points: coordenadasRuta,
                    color: const Color(0xFF00F2FE).withValues(alpha: 0.85),
                    strokeWidth: 4.5,
                  ),
                ],
              ),

              MarkerLayer(markers: markers),
            ],
          ),

          if (!_hasLocationPermission)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.location_off, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'El GPS está desactivado o no tiene permisos de ubicación.',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Positioned(
            bottom: 24,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'btn_route',
                  onPressed: _centerOnRoute,
                  backgroundColor: const Color(0xFF151B2D),
                  foregroundColor: const Color(0xFF00F2FE),
                  mini: true,
                  child: const Icon(Icons.fullscreen),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'btn_user',
                  onPressed: _centerOnUser,
                  backgroundColor: const Color(0xFF00F2FE),
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.gps_fixed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
