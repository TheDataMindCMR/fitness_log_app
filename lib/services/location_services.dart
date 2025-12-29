import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class LocationService {
  final Location _location = Location();

  // 1. Obtenir la position une seule fois 
  Future<LocationData?> getCurrentLocation() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) return null;
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return null;
    }

    return await _location.getLocation();
  }

  // 2. SUIVRE LA POSITION EN TEMPS RÉEL (Pour le tracking de course)
  Stream<LocationData> get locationStream {
    _location.changeSettings(
      accuracy: LocationAccuracy.high,
      interval: 5000, // Mise à jour toutes les 5 secondes
      distanceFilter: 5, // Uniquement si on bouge de 5 mètres
    );
    return _location.onLocationChanged;
  }
}