import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/photo_service.dart';

class PhotoPickerWidget extends StatelessWidget {
  final List<String> fotosPaths;
  final Future<void> Function()? onBeforePick;

  final Function(String path) onPhotoAdded;
  final Function(String path) onPhotoDeleted;

  final String puntoId;

  const PhotoPickerWidget({
    super.key,
    required this.fotosPaths,
    required this.onPhotoAdded,
    required this.onPhotoDeleted,
    this.onBeforePick,
    required this.puntoId,
  });

  // Abre el diálogo para elegir origen de la imagen
  void _showSourceSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151B2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF00F2FE)),
                title: const Text(
                  'Cámara',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFF00F2FE),
                ),
                title: const Text(
                  'Galería',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Guarda la imagen seleccionada en el almacenamiento local permanente.
  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    if (onBeforePick != null) {
      await onBeforePick!();
    }
    final file = await PhotoService.pickPhoto(source);
    if (file != null) {
      final savedPath = await PhotoService.savePhotoLocally(file, puntoId);
      if (savedPath != null) {
        onPhotoAdded(savedPath);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al guardar la imagen localmente'),
            ),
          );
        }
      }
    }
  }

  // Muestra visor de imagen en pantalla completa
  void _viewFullScreen(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: Image.file(
                File(path),
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fotos de la Zona',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: fotosPaths.length + 1,
            itemBuilder: (ctx, index) {
              // El primer elemento es el botón de agregar
              if (index == 0) {
                return GestureDetector(
                  onTap: () => _showSourceSelector(context),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12, bottom: 8, top: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151B2D),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white12,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          color: Color(0xFF00F2FE),
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Añadir Foto',
                          style: TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Los siguientes son las imágenes existentes
              final path = fotosPaths[index - 1];
              final file = File(path);

              return Stack(
                children: [
                  GestureDetector(
                    onTap: () => _viewFullScreen(context, path),
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(
                        right: 12,
                        bottom: 8,
                        top: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                        image: file.existsSync()
                            ? DecorationImage(
                                image: FileImage(file),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: !file.existsSync()
                          ? const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.white30,
                              ),
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 14,
                    child: GestureDetector(
                      onTap: () async {
                        // Primero eliminamos del disco físico
                        await PhotoService.deletePhoto(path);
                        // Luego notificamos al estado
                        onPhotoDeleted(path);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
