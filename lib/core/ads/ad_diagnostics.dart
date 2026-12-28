import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum AdStage { plugin, consent, initialization, loading, presentation, reward }

class AdFailure {
  const AdFailure(this.stage, this.code, this.message);
  final AdStage stage;
  final String code;
  final String message;
  String get description => '${stage.name}/$code: $message';
}

/// In-memory developer diagnostics only; never sent to an analytics endpoint.
class AdDiagnostics {
  AdFailure? lastFailure;
  void clear() => lastFailure = null;

  void record(AdStage stage, String code, String message) {
    lastFailure = AdFailure(stage, code, message);
    if (!kReleaseMode) debugPrint('[GridArena Ads] ${lastFailure!.description}');
  }

  void exception(AdStage stage, Object error) {
    if (error is MissingPluginException) {
      record(AdStage.plugin, 'missing_plugin', 'Native Ads plugin is unavailable. Stop and reinstall the app; hot reload is insufficient.');
    } else if (error is TimeoutException) {
      record(stage, 'timeout', 'The SDK did not respond before the loading timeout.');
    } else if (error is PlatformException) {
      record(stage, error.code, error.message ?? 'Platform request failed.');
    } else {
      record(stage, error.runtimeType.toString(), error.toString());
    }
  }
}
