import 'package:geolocator/geolocator.dart';

class GpsStatus {
  final bool enabled;
  final bool permissionGranted;
  final double? latitude;
  final double? longitude;
  final double? speedKmh;
  final String message;

  const GpsStatus({
    this.enabled = false,
    this.permissionGranted = false,
    this.latitude,
    this.longitude,
    this.speedKmh,
    this.message = 'GPS Disabled',
  });
}

class GpsService {
  Future<GpsStatus> fetchCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const GpsStatus(
          enabled: false,
          message: 'Device location services are disabled.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const GpsStatus(
          enabled: false,
          permissionGranted: false,
          message: 'Location permission denied. Fictional game map remains active.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return GpsStatus(
        enabled: true,
        permissionGranted: true,
        latitude: pos.latitude,
        longitude: pos.longitude,
        speedKmh: (pos.speed * 3.6).clamp(0, 120),
        message: 'Live GPS Active',
      );
    } catch (e) {
      return GpsStatus(
        enabled: false,
        message: 'GPS unavailable ($e)',
      );
    }
  }
}
