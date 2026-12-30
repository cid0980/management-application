import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/attendance/shop_wifi.dart';
import 'location_reader.dart' show FixProblem;

/// What one look at the phone's Wi-Fi gave.
class WifiSeen {
  const WifiSeen.on(ShopWifi this.wifi) : problem = null;
  const WifiSeen.problem(FixProblem this.problem) : wifi = null;

  final ShopWifi? wifi;

  /// [FixProblem.notOnWifi], or why the phone would not say the name.
  final FixProblem? problem;
}

/// THE WI-FI THE PHONE IS ON, AT THE MOMENT OF A PUNCH
///
/// Android tells an app the name only while its location is allowed and
/// switched on, so both are asked for first, as for a location reading.
abstract class WifiReader {
  Future<WifiSeen> readOnce();
}

class DeviceWifiReader implements WifiReader {
  const DeviceWifiReader();

  static const _channel = MethodChannel('fm_shop/shop_wifi');

  @override
  Future<WifiSeen> readOnce() async {
    try {
      var allowed = await Geolocator.checkPermission();
      if (allowed == LocationPermission.denied) {
        allowed = await Geolocator.requestPermission();
      }
      if (allowed != LocationPermission.always &&
          allowed != LocationPermission.whileInUse) {
        return const WifiSeen.problem(FixProblem.denied);
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const WifiSeen.problem(FixProblem.serviceOff);
      }
      final m = await _channel.invokeMapMethod<String, Object?>('read');
      if (m == null) return const WifiSeen.problem(FixProblem.failed);
      if (m['on'] != true) return const WifiSeen.problem(FixProblem.notOnWifi);
      final wifi = ShopWifi.fromMap(m);
      return wifi == null
          ? const WifiSeen.problem(FixProblem.failed)
          : WifiSeen.on(wifi);
    } catch (_) {
      return const WifiSeen.problem(FixProblem.failed);
    }
  }

  static Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<bool>('openSettings');
    } catch (_) {
      // No such page on this phone: the person was told what to do.
    }
  }
}
