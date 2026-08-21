import 'package:latlong2/latlong.dart';
import '../models/punto_inspeccion.dart';

const String municipioDefault = 'Arístides Bastidas';
const String estadoDefault = 'Yaracuy';

// Ruta optimizada de 10 puntos (inicio y fin en Plaza Bolívar)
final List<PuntoInspeccion> puntosRuta = [
  PuntoInspeccion(
    id: 'AB-00',
    nombre: 'Plaza Bolívar',
    lat: 10.246110,
    lon: -68.845824,
    orden: 0,
  ),
  PuntoInspeccion(
    id: 'AB-01',
    nombre: 'Via Dividive',
    lat: 10.240956,
    lon: -68.848386,
    orden: 1,
  ),
  PuntoInspeccion(
    id: 'AB-02',
    nombre: 'Ceiba Tambora',
    lat: 10.246699,
    lon: -68.848585,
    orden: 2,
  ),
  PuntoInspeccion(
    id: 'AB-03',
    nombre: 'Ambulatorio Ramon Garces',
    lat: 10.253458,
    lon: -68.852327,
    orden: 3,
  ),
  PuntoInspeccion(
    id: 'AB-04',
    nombre: 'Banco Obrero',
    lat: 10.250798,
    lon: -68.846050,
    orden: 4,
  ),
  PuntoInspeccion(
    id: 'AB-05',
    nombre: 'Cancha Aristides Bastidas',
    lat: 10.252219,
    lon: -68.841150,
    orden: 5,
  ),
  PuntoInspeccion(
    id: 'AB-06',
    nombre: 'Estadio Softball',
    lat: 10.249395,
    lon: -68.839482,
    orden: 6,
  ),
  PuntoInspeccion(
    id: 'AB-07',
    nombre: 'Entrada San Pablo',
    lat: 10.248659,
    lon: -68.833653,
    orden: 7,
  ),
  PuntoInspeccion(
    id: 'AB-08',
    nombre: 'Entrada Centro',
    lat: 10.247550,
    lon: -68.838058,
    orden: 8,
  ),
  PuntoInspeccion(
    id: 'AB-09',
    nombre: 'C.D Luisa Morales',
    lat: 10.246280,
    lon: -68.843659,
    orden: 9,
  ),
];

// Obtiene las coordenadas completas incluyendo el cierre del circuito para pintar la Polyline
List<LatLng> get coordenadasRuta {
  final coords = puntosRuta.map((p) => LatLng(p.lat, p.lon)).toList();
  // Cerrar el circuito conectando el último punto de regreso a Plaza Bolívar
  coords.add(LatLng(puntosRuta.first.lat, puntosRuta.first.lon));
  return coords;
}
