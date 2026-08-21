# 🗺️ Guía de Ruta Offline-First - Arístides Bastidas (Yaracuy)

Una aplicación móvil desarrollada en **Flutter (exclusiva para Android)** diseñada para operar **100% offline**. Permite a técnicos e inspectores realizar levantamientos en terreno a lo largo de una ruta optimizada de 10 puntos de control en el Municipio Arístides Bastidas, Estado Yaracuy, registrando formularios de checklist, almacenando fotos locales y exportando reportes en formatos **PDF**, **Excel** y **Word**.

---

## 📌 Características Principales

- 🗺️ **Mapa Offline de la Ruta (`flutter_map`)**:
  - Renderizado de mapa OpenStreetMap con un proveedor de caché local en disco (`CustomCachedTileProvider`).
  - Polyline de circuito cerrado que conecta los 10 puntos desde Plaza Bolívar de inicio a fin:
    `Plaza Bolívar (AB-00) → Via Dividive → Ceiba Tambora → Ambulatorio Ramon Garces → Banco Obrero → Cancha Aristides Bastidas → Estadio Softball → Entrada San Pablo → Entrada Centro → C.D Luisa Morales → Plaza Bolívar (AB-00)`.
  - Rastreo en vivo mediante GPS con marcador dinámico para la posición del usuario.
  - Controles de cámara para centrar la vista en el usuario o ajustar el encuadre a la ruta completa.

- 📋 **Checklist de Inspección (7 Secciones)**:
  - **1. Personal Responsable**: Prellenado obligatorio (*Estado: Yaracuy*, *Municipio: Arístides Bastidas*) + datos del técnico y cédula.
  - **2. Cámaras**: Conteo, estado de cámaras y estado físico del lugar/poste.
  - **3. Infraestructura y Redes**: Suministro eléctrico, multi-selección de tecnologías de conexión (Fibra Óptica, Radioenlace, Satelital, DSL, Móvil), empresa a contactar y permisos.
  - **4. Entorno y Riesgos**: Identificación de riesgos ambientales y de vandalismo.
  - **5. Mantenimiento**: Registro de trabajo realizado, selector de fecha (`DatePicker`) y detalles.
  - **6. Clasificación Final y Cierre**: Estado del punto (*Aprobado*, *Aprobado con observaciones*, *Rechazado*) y observaciones generales.
  - **7. Galería de Fotos**: Captura mediante cámara o galería con guardado permanente en el almacenamiento local.

- 💾 **Persistencia Offline (SQLite)**:
  - Base de datos SQLite (`sqflite`) para almacenar y consultar el estado de inspección de cada punto.
  - Almacenamiento seguro de fotos en el directorio local de documentos de la app (`getApplicationDocumentsDirectory()`).

- 📄 **Exportación de Reportes 100% Offline**:
  - **PDF**: Reporte formal multi-página estructurado con tablas e imágenes adjuntas por punto (`pdf` + `printing`).
  - **Excel (.xlsx)**: Matriz de datos tabular generada con `excel` v4.
  - **Word (.docx)**: Generación nativa en Dart del estándar OpenXML en formato ZIP sin depender de plantillas externas.
  - Funcionalidades para **Abrir** localmente o **Compartir** mediante `share_plus`.

- 🚀 **Integración Continua (CI/CD)**:
  - Pipeline de GitHub Actions en `.github/workflows/ci_cd.yml` que valida formateo (`dart format`), análisis estático (`flutter analyze`), construye el APK en modo release (`flutter build apk --release`) y genera automáticamente un Tag y Release en GitHub con el binario ejecutable.

---

## 📂 Estructura del Proyecto (Feature-First)

```
lib/
├── main.dart                      # Inicialización SQLite, tema oscuro y punto de entrada
├── data/
│   └── ruta_aristides.dart        # Metadatos estáticos y coordenadas de la ruta
├── models/
│   └── punto_inspeccion.dart      # Modelo de datos y mapeo a SQLite
├── database/
│   └── database_helper.dart       # Gestor SQLite y método de fusión de datos
├── services/
│   ├── location_service.dart      # Permisos y stream de geolocalización GPS
│   ├── photo_service.dart         # Captura e importación de fotos con almacenamiento local
│   ├── export_service.dart        # Generador de reportes PDF, Excel y Word
│   └── tile_provider.dart         # Proveedor de mapa con caché local de tiles OSM
├── screens/
│   ├── home_screen.dart           # Dashboard principal y barra de progreso
│   ├── mapa_screen.dart           # Visualización del mapa, polyline y rastreo GPS
│   ├── formulario_screen.dart     # Formulario de 7 secciones por punto
│   └── exportar_screen.dart       # Panel de exportación y compartición de reportes
└── widgets/
    ├── punto_card.dart            # Tarjeta interactiva de estado por punto
    └── photo_picker_widget.dart   # Visor y selector horizontal de imágenes
```

---

## 🛠️ Requisitos e Instalación Local

### Requisitos Previos:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Versión 3.22.0 o superior).
- [Dart SDK](https://dart.dev/get-started/sdk) (3.11.5 o superior).
- Java JDK 17.
- Android Studio / VSCode con extensión de Flutter.

### Pasos de Instalación:

1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/tu-usuario/KamisMAP.git
   cd KamisMAP
   ```

2. **Obtener las dependencias:**
   ```bash
   flutter pub get
   ```

3. **Verificar que el código no tenga errores:**
   ```bash
   flutter analyze
   ```

4. **Ejecutar en un dispositivo Android o Emulador:**
   ```bash
   flutter run
   ```

---

## 🧪 Comandos de Validación y Formateo

Para mantener la calidad de código exigida por el pipeline de CI/CD:

```bash
# Comprobar análisis estático (debe retornar 0 problemas)
flutter analyze

# Formatear el código fuente según las reglas oficiales de Dart
dart format .

# Comprobar que el formateo sea correcto antes de enviar un commit
dart format --set-exit-if-changed .

# Compilar APK de Producción
flutter build apk --release
```

---

## 🤖 Pipeline de CI/CD (GitHub Actions)

El repositorio incluye una configuración automatizada en `.github/workflows/ci_cd.yml` que ejecuta:

1. **Format Check**: `dart format --set-exit-if-changed .`
2. **Static Analysis**: `flutter analyze`
3. **Build APK**: `flutter build apk --release`
4. **Automated Release**: Genera un Tag y una **GitHub Release** publicando el archivo `app-release.apk` para descarga inmediata.

---

## 🤝 Cómo Contribuir

¡Las contribuciones son bienvenidas! Para colaborar en el proyecto:

1. Realiza un **Fork** del repositorio.
2. Crea una rama para tu característica o corrección:
   ```bash
   git checkout -b feature/nueva-caracteristica
   ```
3. Asegúrate de ejecutar `dart format .` y `flutter analyze` antes de confirmar tus cambios.
4. Envía tus cambios con un commit descriptivo:
   ```bash
   git commit -m "feat: agrega nueva funcionalidad"
   ```
5. Publica la rama en tu fork:
   ```bash
   git push origin feature/nueva-caracteristica
   ```
6. Abre un **Pull Request** detallando tus cambios.

---

## 📄 Licencia

Este proyecto es de uso privado y privado para inspección de rutas offline en Arístides Bastidas, Yaracuy.
