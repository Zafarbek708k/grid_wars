import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class AppPackageVersion {
  static const _channel = MethodChannel('gridarena/app_info');
  static const _configuredFallback = String.fromEnvironment(
    'GRID_ARENA_VERSION',
  );
  static const _debugFallback = '1.0.18';
  static const _releaseFallback = '1.0.20';

  static String get _fallbackVersion {
    if (_configuredFallback.isNotEmpty) return _configuredFallback;
    return kDebugMode ? _debugFallback : _releaseFallback;
  }

  static Future<String> get() async {
    try {
      final nativeVersion = await _channel.invokeMethod<String>('version');
      if (nativeVersion != null && nativeVersion.trim().isNotEmpty) {
        return nativeVersion.trim();
      }
    } on PlatformException {
      // Hot restart can leave newly added native channels unavailable.
    } on MissingPluginException {
      // Keep old debug shells testable; release builds fall back to the new version.
    }
    return _fallbackVersion;
  }
}
