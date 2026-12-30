import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'wifi_reader.dart';

/// What one location reading gave.
enum FixProblem {
  denied,
  serviceOff,
  mocked,
  failed,

  /// The phone is on no Wi-Fi, or not the shop's (wifi_reader.dart).
  notOnWifi,
}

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

/// Tests replace this to see which settings page would open.
@visibleForTesting
Future<void> Function(FixProblem problem)? debugSettingsOpener;

/// Opens the phone's own settings page that fixes [problem]: the location
/// switch when it is off, the app's permissions when it is not allowed.
Future<void> openPhoneSettingsFor(FixProblem problem) async {
  final fake = debugSettingsOpener;
  if (fake != null) return fake(problem);
  try {
    if (problem == FixProblem.notOnWifi) {
      await DeviceWifiReader.openSettings();
    } else if (problem == FixProblem.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  } catch (_) {
    // No settings page to open on this phone: the person was told what to do.
  }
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
