import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class CustomCachedTileProvider extends TileProvider {
  CustomCachedTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final url = getTileUrl(coordinates, options);
    final key = '${coordinates.z}_${coordinates.x}_${coordinates.y}';
    return CachedTileImage(url, key);
  }
}

class CachedTileImage extends ImageProvider<CachedTileImage> {
  final String url;
  final String cacheKey;

  CachedTileImage(this.url, this.cacheKey);

  @override
  Future<CachedTileImage> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<CachedTileImage>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    CachedTileImage key,
    Future<ui.Codec> Function(
      ui.ImmutableBuffer, {
      ui.TargetImageSize Function(int, int)? getTargetSize,
    })
    decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: 1.0,
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<ImageProvider>('Image provider', this),
        DiagnosticsProperty<CachedTileImage>('Image key', key),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(
    CachedTileImage key,
    Future<ui.Codec> Function(
      ui.ImmutableBuffer, {
      ui.TargetImageSize Function(int, int)? getTargetSize,
    })
    decode,
  ) async {
    try {
      final cacheDir = await getTemporaryDirectory();
      // Guardamos en la subcarpeta temporal 'map_tiles'
      final file = File('${cacheDir.path}/map_tiles/$cacheKey.png');

      // 1. Si el tile ya está en caché local, se lee del disco
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (bytes.isNotEmpty) {
          final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
          return await decode(buffer);
        }
      }

      // 2. Si no está en caché, intentamos descargarlo
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        if (bytes.isNotEmpty) {
          // Guardamos en caché local para futuros accesos offline
          await file.create(recursive: true);
          await file.writeAsBytes(bytes);

          final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
          return await decode(buffer);
        }
      }
    } catch (e) {
      // Ocurre cuando está offline o hay problemas de red
      debugPrint('Error o modo offline cargando tile: $e');
    }

    // 3. Fallback en caso de error o estar offline: Retornar un pixel de 1x1 transparente
    final transparentBytes = Uint8List.fromList([
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
      0,
      0,
      0,
      13,
      73,
      72,
      68,
      82,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      1,
      8,
      6,
      0,
      0,
      0,
      31,
      21,
      196,
      137,
      0,
      0,
      0,
      11,
      73,
      68,
      65,
      84,
      120,
      156,
      99,
      96,
      0,
      0,
      0,
      2,
      0,
      1,
      226,
      33,
      188,
      51,
      0,
      0,
      0,
      0,
      73,
      69,
      78,
      68,
      174,
      66,
      96,
      130,
    ]);
    final buffer = await ui.ImmutableBuffer.fromUint8List(transparentBytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) {
    if (other is! CachedTileImage) return false;
    return url == other.url && cacheKey == other.cacheKey;
  }

  @override
  int get hashCode => Object.hash(url, cacheKey);
}
