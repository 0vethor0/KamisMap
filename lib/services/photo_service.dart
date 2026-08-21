import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PhotoService {
  static final ImagePicker _picker = ImagePicker();

  // Solicita los permisos necesarios y toma/selecciona una foto
  static Future<File?> pickPhoto(ImageSource source) async {
    // 1. Solicitar permisos de Android
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) return null;
    } else {
      // Para galería
      final status = await Permission.photos.request();
      // Nota: En Android 13+, Permission.photos es el correcto. En versiones más antiguas
      // fallback a storage. permission_handler gestiona esto de forma interna.
      if (status.isDenied) {
        final storageStatus = await Permission.storage.request();
        if (!storageStatus.isGranted) return null;
      }
    }

    // 2. Ejecutar captura/selección de imagen
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Compresión para optimizar consumo de espacio
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      // Manejar excepciones de captura
      return null;
    }
    return null;
  }

  // Guarda una foto en el directorio de documentos de la aplicación (almacenamiento robusto local)
  static Future<String?> savePhotoLocally(File file, String puntoId) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${appDir.path}/photos');

      // Crear la carpeta si no existe
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }

      // Nombre de archivo único usando ID del punto y timestamp
      final fileName =
          '${puntoId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String targetPath = '${photosDir.path}/$fileName';

      // Copiar el archivo al directorio permanente
      final savedFile = await file.copy(targetPath);
      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  // Elimina una foto física del almacenamiento local
  static Future<bool> deletePhoto(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
    } catch (e) {
      // Ignorar error al eliminar
    }
    return false;
  }
}
