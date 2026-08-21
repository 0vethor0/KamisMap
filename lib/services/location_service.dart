import 'package:geolocator/geolocator.dart';

class LocationService {
  // Verifica y solicita permisos de ubicación
  static Future<bool> requestLocationPermission() async {
    // Primero verificamos el estado del servicio
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Obtiene la ubicación actual del usuario de forma asíncrona optimizado para offline
  static Future<Position?> getCurrentLocation() async {
    final hasPermission = await requestLocationPermission();
    if (!hasPermission) return null;

    try {
      final locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 7),
        forceLocationManager:
            true, // Optimizado offline: usa GPS nativo directamente
      );
      return await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } catch (e) {
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
      } catch (_) {
        return null;
      }
    }
  }

  // Obtiene un stream continuo de actualizaciones de posición optimizado para offline
  static Stream<Position> getLocationStream() {
    final locationSettings = AndroidSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 3, // Notifica al mover 3 metros
      intervalDuration: const Duration(seconds: 2),
      forceLocationManager:
          true, // Optimizado offline: usa GPS nativo directamente
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
