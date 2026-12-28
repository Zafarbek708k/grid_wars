import 'package:flutter/services.dart';

abstract final class AppPackageVersion {
  static const _channel = MethodChannel('gridarena/app_info');

  static Future<String?> get() async {
    try {
      return await _channel.invokeMethod<String>('version');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
