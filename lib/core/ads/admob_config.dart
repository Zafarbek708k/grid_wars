import 'package:flutter/foundation.dart';

/// Native App IDs must also be present in AndroidManifest.xml / Info.plist.
/// App IDs (~) and rewarded ad-unit IDs (/) are different identifiers.
abstract final class AdMobConfig {
  static const androidAppId = 'ca-app-pub-8502761848934138~1183219450';
  static const androidRewardedId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
    defaultValue: 'ca-app-pub-8502761848934138/6691243148',
  );
  static const iosRewardedId = String.fromEnvironment('ADMOB_IOS_REWARDED_ID');
  static const androidBannerId = String.fromEnvironment('ADMOB_ANDROID_BANNER_ID', defaultValue: 'ca-app-pub-8502761848934138/5924794684');
  static const iosBannerId = String.fromEnvironment('ADMOB_IOS_BANNER_ID');
  static const debugConsentDevices = String.fromEnvironment('ADMOB_TEST_DEVICE_IDS');
  static const debugConsentRegion = String.fromEnvironment('ADMOB_DEBUG_GEOGRAPHY');

  // These identifiers apply only to local testing and are never passed in a
  // production build. No physical-device identifier is committed to source.
  static List<String> get testDeviceIds =>
      kReleaseMode ? const [] : debugConsentDevices.split(',').map((value) => value.trim()).where((value) => value.isNotEmpty).toList();

  // Only change after replacing the sample GADApplicationIdentifier in Info.plist
  // with a real iOS App ID belonging to the same publisher as iosRewardedId.
  static const iosLiveConfigured = false;

  static String? get rewardedId {
    if (kIsWeb || !{TargetPlatform.android, TargetPlatform.iOS}.contains(defaultTargetPlatform)) {
      return null;
    }
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!kReleaseMode) {
      return android ? 'ca-app-pub-3940256099942544/5224354917' : 'ca-app-pub-3940256099942544/1712485313';
    }
    if (!android && !iosLiveConfigured) return null;
    final value = android ? androidRewardedId : iosRewardedId;
    // Never fall back to a sample ad or confuse an App ID with an ad-unit ID
    // in a release. Missing configuration simply leaves offline games intact.
    return RegExp(r'^ca-app-pub-8502761848934138/\d{10}$').hasMatch(value) ? value : null;
  }

  static bool get enabled => rewardedId != null;

  static String? get bannerId {
    if (kIsWeb || !{TargetPlatform.android, TargetPlatform.iOS}.contains(defaultTargetPlatform)) {
      return null;
    }
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!kReleaseMode) {
      return android ? 'ca-app-pub-3940256099942544/9214589741' : 'ca-app-pub-3940256099942544/2435281174';
    }
    if (!android && !iosLiveConfigured) return null;
    final value = android ? androidBannerId : iosBannerId;
    return RegExp(r'^ca-app-pub-8502761848934138/\d{10}$').hasMatch(value) ? value : null;
  }
}
