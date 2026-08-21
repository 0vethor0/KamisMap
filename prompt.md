plan de acción estructurado a nivel de código para completar la implementación:

### 1. Sistema de Autoguardado (Corrección de la Cámara)

Cuando Android destruye la actividad por falta de memoria, el estado de los controladores se pierde. La solución es persistir el borrador en SQLite justo antes de abrir el `ImagePicker`.

**En `lib/widgets/photo_picker_widget.dart`:**
Debes inyectar un callback que notifique a la pantalla principal antes de invocar la cámara.

```dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotoPickerWidget extends StatelessWidget {
  final Function(String) onPhotoSelected;
  final VoidCallback? onBeforePick; // <-- Nuevo callback

  const PhotoPickerWidget({
    Key? key,
    required this.onPhotoSelected,
    this.onBeforePick, // <-- Añadir al constructor
  }) : super(key: key);

  Future<void> _pickImage(ImageSource source) async {
    // 1. Ejecutar autoguardado antes de abrir la cámara
    if (onBeforePick != null) {
      onBeforePick!(); 
    }
    
    // 2. Abrir la cámara/galería
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    
    if (image != null) {
      onPhotoSelected(image.path);
    }
  }

  // ... resto de tu código de UI (botones para cámara/galería)
}

```

**En `lib/screens/formulario_screen.dart`:**
Implementa el método de autoguardado y pásalo al widget.

```dart
// Añade este método en tu State
Future<void> _autoSaveDraft() async {
  // Construye el objeto con los datos actuales (incluso si están incompletos)
  final borrador = PuntoInspeccion(
    id: widget.puntoId ?? 'borrador_temp',
    observaciones: _observacionesController.text,
    // ... mapea el resto de los campos actuales
  );

  // Guarda en SQLite usando tu DatabaseHelper
  await DatabaseHelper.instance.insertOrUpdate(borrador);
}

// Al construir el widget de la foto:
PhotoPickerWidget(
  onPhotoSelected: (path) {
    setState(() {
      _photoPath = path;
    });
  },
  onBeforePick: _autoSaveDraft, // <-- Inyectar el callback
)

```

### 2. Títulos y Descripciones en los Marcadores

Para darle contexto visual al usuario sin que tenga que interactuar con el mapa, modificaremos la capa de marcadores.

**En `lib/screens/mapa_screen.dart`:**
Busca tu `MarkerLayer` y actualiza el `builder` o `child` del `Marker`.

```dart
MarkerLayer(
  markers: puntosRuta.map((punto) {
    return Marker(
      point: LatLng(punto.lat, punto.lon),
      width: 120, // Aumentar ancho para que quepa el texto
      height: 60, // Aumentar altura
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.blueAccent),
            ),
            child: Text(
              punto.nombre, // <-- Muestra "Plaza Bolívar", etc.
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.location_on, color: Colors.red, size: 30),
        ],
      ),
    );
  }).toList(),
)

```

### 3. Renderizado Vectorial Offline (PMTiles)

El cambio de Raster (OpenStreetMap) a Vectorial Offline requiere un par de pasos para poder leer el archivo `.pmtiles` desde el almacenamiento.

**Paso A: Registrar en `pubspec.yaml**`
Asegúrate de tener las dependencias y el asset registrado:

```yaml
dependencies:
  flutter_map: ^6.0.0
  vector_map_tiles: ^5.0.0
  vector_map_tiles_pmtiles: ^2.0.0
  path_provider: ^2.1.1
  
assets:
  - assets/san_pablo.pmtiles

```

**Paso B: Copiar el Asset y Cargar el Mapa (`mapa_screen.dart`)**
El motor de PMTiles generalmente necesita leer el archivo desde el sistema de archivos (almacenamiento local), no directamente desde los assets empaquetados.

```dart
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:vector_map_tiles_pmtiles/vector_map_tiles_pmtiles.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

// 1. Método para inicializar (llámalo en el initState)
Future<String> _initOfflineMap() async {
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/san_pablo.pmtiles';
  final file = File(path);

  if (!await file.exists()) {
    // Copiar de assets al almacenamiento interno
    final data = await rootBundle.load('assets/san_pablo.pmtiles');
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    await file.writeAsBytes(bytes);
  }
  return path;
}

// 2. Configurar el VectorTileLayer en tu FlutterMap
VectorTileLayer(
  theme: ProvidedThemes.lightTheme(),
  tileProviders: TileProviders({
    'openmaptiles': PmTilesVectorTileProvider(
      url: pathAlArchivoLocal, // El path que retorna _initOfflineMap()
    ),
  }),
)

```

### 4. Trazado Congruente de Rutas

Noté en el fragmento de `ruta_aristides.dart` que ya empezaste a precargar la lista larga de `LatLng` para hacer la curva de las calles de San Pablo. Solo asegúrate de que al dibujar la `Polyline` en tu `mapa_screen.dart`, estés iterando sobre esa lista exacta (`coordenadasRuta`) y no sobre los `puntosRuta` principales.

```dart
PolylineLayer(
  polylines: [
    Polyline(
      points: coordenadasRuta, // <-- Usar la lista detallada de cientos de puntos
      color: Colors.blue,
      strokeWidth: 4.0,
    ),
  ],
)

```
