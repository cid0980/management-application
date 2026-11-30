import 'package:geolocator/geolocator.dart';

/// What one location reading gave.
enum FixProblem { denied, serviceOff, mocked, failed }

class LocationFix {
  const LocationFix.ok(this.lat, this.lng, this.accuracyM) : problem = null;
  const LocationFix.problem(FixProblem this.problem)
    : lat = 0,
      lng = 0,
      accuracyM = 0;

  final double lat;
  final double lng;
  final double accuracyM;
  final FixProblem? problem;

  bool get ok => problem == null;
}

/// ONE LOCATION READING, AT THE MOMENT OF A PUNCH
///
/// Asked for "while using the app" only, never in the background. A mock
/// location (Android's developer option, or a fake-GPS app) is refused.
abstract class LocationReader {
  Future<LocationFix> readOnce();
}

class DeviceLocationReader implements LocationReader {
  const DeviceLocationReader();

  @override
  Future<LocationFix> readOnce() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationFix.problem(FixProblem.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationFix.problem(FixProblem.denied);
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (p.isMocked) return const LocationFix.problem(FixProblem.mocked);
      return LocationFix.ok(p.latitude, p.longitude, p.accuracy);
    } catch (_) {
      return const LocationFix.problem(FixProblem.failed);
    }
  }
}
