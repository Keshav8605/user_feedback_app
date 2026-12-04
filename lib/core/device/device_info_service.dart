import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import '../utils/app_logger.dart';

/// Provides a concise human-readable description of the current device.
abstract interface class DeviceInfoService {
  /// Returns a cached summary of the device hardware and OS.
  Future<String> getDeviceSummary();
}

/// [DeviceInfoService] backed by `device_info_plus` with one-time caching.
class DeviceInfoPlusService implements DeviceInfoService {
  /// Creates a [DeviceInfoPlusService].
  DeviceInfoPlusService({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;
  String? _cachedSummary;

  @override
  Future<String> getDeviceSummary() async {
    if (_cachedSummary != null) return _cachedSummary!;

    try {
      if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        _cachedSummary =
            '${info.manufacturer} ${info.model} '
            '(Android ${info.version.release}, SDK ${info.version.sdkInt})';
      } else if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        _cachedSummary = '${info.model} (iOS ${info.systemVersion})';
      } else {
        _cachedSummary = 'Unknown device';
      }
    } catch (e) {
      appLogger.w('Failed to read device info: $e');
      _cachedSummary = 'Unknown device';
    }
    return _cachedSummary!;
  }
}
