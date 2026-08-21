# Plan de Implementación: Mejoras en KamisMAP

Este plan aborda los problemas críticos y las mejoras de UI/UX reportadas, asegurando que la aplicación funcione correctamente en campo sin conexión (offline).

## 1. Problema de la Cámara (Cierre de la app)

**Causa:**
El sistema operativo Android destruye la actividad de Flutter (la aplicación) para liberar memoria RAM cuando se abre la aplicación de cámara nativa. Al tomar la foto y regresar, la app se reinicia. Dado que los datos no se habían guardado en la base de datos, el formulario se reinicia y todo el progreso se pierde.

**Solución Propuesta:**
Implementaremos un mecanismo de **"Autoguardado / Borrador"**. 
Antes de invocar la cámara, la aplicación guardará automáticamente todo el estado actual del formulario en la base de datos local SQLite (sin requerir validaciones completas). De esta forma, si Android cierra la aplicación, al volver a abrirse, el formulario leerá los últimos datos guardados de la base de datos y restaurará toda la información y selecciones.

### Cambios en Código:
- **`formulario_screen.dart`**: Crear método `_autoSaveDraft()` y ejecutarlo justo antes de llamar al selector de fotos.
- **`photo_picker_widget.dart`**: Añadir un callback `onBeforePick` para notificar al formulario que debe guardar los datos antes de abrir la cámara.

---

## 2. Mejoras en el Mapa Offline

### A. Títulos y Descripciones en los Marcadores
**Solución Propuesta:**
Se modificará la capa de marcadores (`MarkerLayer`) en `mapa_screen.dart`. En lugar de mostrar solo el número (ej. "0"), diseñaremos un marcador que incluya el nombre de la parada (ej. "Plaza Bolívar") en una etiqueta (Label) debajo o al lado del pin, para que el usuario tenga un mejor contexto visual inmediato sin tener que tocar el punto.

### B. Trazado Congruente de Rutas (Seguir calles)
**Causa de líneas rectas:**
Actualmente, la variable `coordenadasRuta` en `ruta_aristides.dart` solo une los 10 puntos principales mediante líneas rectas. 
Dado que la aplicación funciona offline, no puede calcular la ruta en tiempo real a través de las calles usando un servidor.

**Solución Propuesta:**
Puesto que la ruta es estática (siempre son los mismos 10 puntos), **pre-calcularemos** el trazado exacto que sigue las calles y manzanas usando un motor de rutas (como OSRM o Google Maps) y exportaremos todas las coordenadas intermedias (cientos de puntos que dibujan la curva de las calles). 
Reemplazaremos el método `coordenadasRuta` en `ruta_aristides.dart` con esta lista detallada de puntos. Al dibujar la Polyline, esta seguirá el camino real de las calles, idéntico a las capturas de Google Maps.

### C. Mayor nivel de detalle e información contextual
Actualmente el mapa usa mosaicos (Tiles) estándar de OpenStreetMap (`tile.openstreetmap.org`). Estos tiles son en formato "Raster" (imágenes PNG).
El formato "Vectorial" offline requiere el uso de archivos `.mbtiles` y paquetes adicionales (`vector_map_tiles`), lo que implica un cambio arquitectónico grande y descargar un archivo pesado de mapa.

> [!WARNING]
> **Pregunta sobre Mapas Vectoriales / Contexto**
> Implementar mapas vectoriales 100% offline desde cero requiere incrustar un archivo de mapa base (.mbtiles) de la región. 
> ¿Estás dispuesto a que el tamaño de la aplicación aumente (por ej. +50MB a +100MB) para incluir los datos vectoriales detallados offline, o prefieres que configuremos un estilo de Raster Tile mucho más detallado (como Mapbox) que la app cacheará (guardará) en el teléfono cuando el usuario visualice el mapa por primera vez con internet?

> [!IMPORTANT]
> Por favor, revisa el plan. Una vez aprobado, generaré la ruta detallada y aplicaré las correcciones de la cámara inmediatamente.
