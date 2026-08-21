# Lista de Tareas - Mejoras KamisMAP

- [ ] **1. Preparar mapa offline vector**
  - [x] Descargar y extraer el archivo `.pmtiles` de la zona de San Pablo con `pmtiles.exe`.
  - [ ] Registrar `assets/san_pablo.pmtiles` en `pubspec.yaml`
  - [ ] Copiar el archivo `.pmtiles` de assets al almacenamiento de documentos en el inicio de la app.

- [ ] **2. Corrección del Formulario y Cámara (Autoguardado)**
  - [ ] Añadir callback `onBeforePick` en `PhotoPickerWidget`
  - [ ] Implementar `_autoSaveDraft()` en `FormularioScreen`
  - [ ] Invocar `_autoSaveDraft()` antes de abrir el selector de imágenes de la cámara o galería

- [ ] **3. Visualización de Marcadores en el Mapa**
  - [ ] Modificar `MarkerLayer` en `mapa_screen.dart` para mostrar el nombre del punto (ej. "Plaza Bolívar") al lado o debajo del pin numérico.

- [ ] **4. Trazado Congruente de Rutas**
  - [ ] Precalcular la ruta exacta siguiendo calles usando OSRM/Maps.
  - [ ] Reemplazar la lista simple de coordenadas en `ruta_aristides.dart` por la lista detallada de puntos.

- [ ] **5. Cambiar a Renderizado Vectorial en el Mapa**
  - [ ] Cargar `PmTilesVectorTileProvider` con el archivo copiado.
  - [ ] Reemplazar `TileLayer` por `VectorTileLayer` usando `ProtomapsThemes.light()`.

- [ ] **6. Verificación**
  - [ ] Ejecutar `flutter analyze` para verificar que compile sin errores de tipos o linting.
  - [ ] Compilar el APK y documentar resultados en `walkthrough.md`.
