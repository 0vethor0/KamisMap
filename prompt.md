
---

### 1. `pubspec.yaml` (dependencias recomendadas)

```yaml
name: ruta_aristides_bastidas
description: Guía de ruta offline - Aristides Bastidas
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # Mapa
  flutter_map: ^7.0.2
  latlong2: ^0.9.1

  # GPS
  geolocator: ^13.0.1
  permission_handler: ^11.3.1

  # Base de datos y almacenamiento
  sqflite: ^2.3.3+1
  path: ^1.9.0
  path_provider: ^2.1.4

  # Cámara y galería
  image_picker: ^1.1.2

  # Exportación
  pdf: ^3.11.1
  excel: ^4.0.6
  docx_template: ^0.4.0          # o usar pdf + printing
  printing: ^5.13.3
  open_file: ^3.5.4
  share_plus: ^10.0.2

  # Utilidades
  intl: ^0.19.0
  uuid: ^4.5.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/
```

---

### 2. Modelo de datos (`lib/models/punto_inspeccion.dart`)

```dart
class PuntoInspeccion {
  final String id;               // ej: "AB-01"
  final String nombre;
  final double lat;
  final double lon;
  final int orden;               // orden en la ruta

  // Formulario
  String? tecnicoResponsable;
  String? cedula;
  int? cantidadCamaras;
  String? estadoCamaras;         // Muy malo, Malo, Aceptable, Excelente, Óptimo
  String? estadoLugar;
  bool? hayLuzElectrica;
  List<String> tiposConexion;
  String? empresaContactar;
  String? permisosTramitar;
  List<String> entornoRiesgos;
  bool? seRealizoMantenimiento;
  DateTime? fechaMantenimiento;
  String? detalleMantenimiento;
  String? clasificacionFinal;
  String? observacionesGenerales;
  List<String> fotosPaths;       // rutas locales de las imágenes

  PuntoInspeccion({
    required this.id,
    required this.nombre,
    required this.lat,
    required this.lon,
    required this.orden,
    this.tecnicoResponsable,
    this.cedula,
    this.cantidadCamaras,
    this.estadoCamaras,
    this.estadoLugar,
    this.hayLuzElectrica,
    this.tiposConexion = const [],
    this.empresaContactar,
    this.permisosTramitar,
    this.entornoRiesgos = const [],
    this.seRealizoMantenimiento,
    this.fechaMantenimiento,
    this.detalleMantenimiento,
    this.clasificacionFinal,
    this.observacionesGenerales,
    this.fotosPaths = const [],
  });

  Map<String, dynamic> toMap() { /* implementar */ }
  factory PuntoInspeccion.fromMap(Map<String, dynamic> map) { /* implementar */ }
}
```

---

### 3. Datos fijos de la ruta (`lib/data/ruta_aristides.dart`)

```dart
import 'package:latlong2/latlong.dart';
import '../models/punto_inspeccion.dart';

const String municipio = 'Arístides Bastidas';
const String estado = 'Yaracuy';

// Ruta optimizada (inicio y fin en Plaza Bolívar)
final List<PuntoInspeccion> puntosRuta = [
  PuntoInspeccion(id: 'AB-00', nombre: 'Plaza Bolívar', lat: 10.246110, lon: -68.845824, orden: 0),
  PuntoInspeccion(id: 'AB-01', nombre: 'Via Dividive', lat: 10.240956, lon: -68.848386, orden: 1),
  PuntoInspeccion(id: 'AB-02', nombre: 'Ceiba Tambora', lat: 10.246699, lon: -68.848585, orden: 2),
  PuntoInspeccion(id: 'AB-03', nombre: 'Ambulatorio Ramon Garces', lat: 10.253458, lon: -68.852327, orden: 3),
  PuntoInspeccion(id: 'AB-04', nombre: 'Banco Obrero', lat: 10.250798, lon: -68.846050, orden: 4),
  PuntoInspeccion(id: 'AB-05', nombre: 'Cancha Aristides Bastidas', lat: 10.252219, lon: -68.841150, orden: 5),
  PuntoInspeccion(id: 'AB-06', nombre: 'Estadio Softball', lat: 10.249395, lon: -68.839482, orden: 6),
  PuntoInspeccion(id: 'AB-07', nombre: 'Entrada San Pablo', lat: 10.248659, lon: -68.833653, orden: 7),
  PuntoInspeccion(id: 'AB-08', nombre: 'Entrada Centro', lat: 10.247550, lon: -68.838058, orden: 8),
  PuntoInspeccion(id: 'AB-09', nombre: 'C.D Luisa Morales', lat: 10.246280, lon: -68.843659, orden: 9),
  // El punto 0 se repite al final solo para la polyline
];

List<LatLng> get coordenadasRuta {
  final coords = puntosRuta.map((p) => LatLng(p.lat, p.lon)).toList();
  // Cerrar la ruta
  coords.add(LatLng(puntosRuta.first.lat, puntosRuta.first.lon));
  return coords;
}
```

---

### 4. Estructura de carpetas recomendada

```
lib/
├── main.dart
├── data/
│   └── ruta_aristides.dart
├── models/
│   └── punto_inspeccion.dart
├── database/
│   └── database_helper.dart
├── screens/
│   ├── home_screen.dart          // Lista de puntos + acceso a mapa y exportar
│   ├── mapa_screen.dart          // Mapa + polyline + marcadores + GPS
│   ├── formulario_screen.dart    // Checklist completo por punto
│   └── exportar_screen.dart
├── services/
│   ├── location_service.dart
│   ├── photo_service.dart        // Cámara / galería robusta
│   └── export_service.dart       // PDF + Excel + Word
└── widgets/
    ├── punto_card.dart
    └── photo_picker_widget.dart
```

---

### 5. Lógica clave que debe implementar tu agente

**Mapa (flutter_map)**
- Solo mostrar la polyline de la ruta y los marcadores de los 10 puntos.
- Marcador especial para la ubicación GPS del usuario.
- Botón para centrar en el usuario y otro para centrar en toda la ruta.
- Tiles de OpenStreetMap con soporte offline (usar `TileLayer` + cache).

**Formulario por punto**
- Municipio y Estado ya prellenados: `Arístides Bastidas` / `Yaracuy`.
- Secciones exactas:
  1. Personal responsable (Técnico + Cédula)
  2. Cámaras (cantidad + estado cámaras + estado del lugar)
  3. Infraestructura (luz, tipos de conexión, empresa, permisos)
  4. Entorno y riesgos (checkboxes)
  5. Mantenimiento
  6. Clasificación final + observaciones
  7. Fotos de la zona

**Fotos (muy importante)**
- Usar `image_picker`.
- Guardar la imagen en el directorio de la app (`getApplicationDocumentsDirectory`).
- Guardar solo la **ruta local** en SQLite vinculada al `id` del punto.
- Manejar correctamente el ciclo de vida para que la app no se cierre al abrir la cámara.

**Exportación**
Al finalizar el llenado de todos los puntos, permitir generar:
- **PDF** (recomendado para incluir fotos)
- **Excel** (.xlsx)
- **Word** (.docx) – si es complejo, priorizar PDF + Excel

El reporte debe incluir:
- Datos de cada punto (coordenadas + todos los campos del formulario)
- Las fotos asociadas a cada punto

---

