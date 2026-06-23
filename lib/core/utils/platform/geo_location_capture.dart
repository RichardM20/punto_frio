import 'package:geolocator/geolocator.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';

/// Captura coordenadas actuales del dispositivo o navegador.
Future<({double latitude, double longitude})?> captureCurrentGeoLocation() async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const ValidationFailure(
      'No se pudo obtener la ubicación. Revisa los permisos del dispositivo.',
    );
  }
  final enabled = await Geolocator.isLocationServiceEnabled();
  if (!enabled) {
    throw const ValidationFailure('Activa el GPS para capturar la ubicación.');
  }
  final position = await Geolocator.getCurrentPosition();
  return (latitude: position.latitude, longitude: position.longitude);
}
