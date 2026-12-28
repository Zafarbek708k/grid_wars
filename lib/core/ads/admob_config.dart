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
  static const androidBannerId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_ID',
    defaultValue: 'ca-app-pub-8502761848934138/5924794684',
  );
  static const iosBannerId = String.fromEnvironment('ADMOB_IOS_BANNER_ID');
  static const androidInterstitialId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-8502761848934138/8291937728',
  );
  static const iosInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
  );
  static const androidRewardedInterstitialId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-8502761848934138/1200961941',
  );
  static const iosRewardedInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_INTERSTITIAL_ID',
  );
  static const androidNativeId = String.fromEnvironment(
    'ADMOB_ANDROID_NATIVE_ID',
    defaultValue: 'ca-app-pub-8502761848934138/5958464605',
  );
  static const iosNativeId = String.fromEnvironment('ADMOB_IOS_NATIVE_ID');
  static const androidAppOpenId = String.fromEnvironment(
    'ADMOB_ANDROID_APP_OPEN_ID',
    defaultValue: 'ca-app-pub-8502761848934138/9706137923',
  );
  static const iosAppOpenId = String.fromEnvironment('ADMOB_IOS_APP_OPEN_ID');
  static const debugConsentDevices = String.fromEnvironment(
    'ADMOB_TEST_DEVICE_IDS',
  );
  static const debugConsentRegion = String.fromEnvironment(
    'ADMOB_DEBUG_GEOGRAPHY',
  );

  // These identifiers apply only to local testing and are never passed in a
  // production build. No physical-device identifier is committed to source.
  static List<String> get testDeviceIds => kReleaseMode
      ? const []
      : debugConsentDevices
            .split(',')
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toList();

  // Only change after setting a real iOS App ID and separate live iOS unit IDs
  // for every format in Info.plist and this configuration.
  static const iosLiveConfigured = false;

  static String? get rewardedId {
    if (kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }.contains(defaultTargetPlatform)) {
      return null;
    }
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!kReleaseMode) {
      return android
          ? 'ca-app-pub-3940256099942544/5224354917'
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    if (!android && !iosLiveConfigured) return null;
    final value = android ? androidRewardedId : iosRewardedId;
    // Never fall back to a sample ad or confuse an App ID with an ad-unit ID
    // in a release. Missing configuration simply leaves offline games intact.
    return RegExp(r'^ca-app-pub-8502761848934138/\d{10}$').hasMatch(value)
        ? value
        : null;
  }

  static bool get enabled => rewardedId != null;

  static String? get bannerId {
    if (kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }.contains(defaultTargetPlatform)) {
      return null;
    }
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!kReleaseMode) {
      return android
          ? 'ca-app-pub-3940256099942544/9214589741'
          : 'ca-app-pub-3940256099942544/2435281174';
    }
    if (!android && !iosLiveConfigured) return null;
    final value = android ? androidBannerId : iosBannerId;
    return RegExp(r'^ca-app-pub-8502761848934138/\d{10}$').hasMatch(value)
        ? value
        : null;
  }

  static String? get interstitialId => _platformUnit(
    androidTest: 'ca-app-pub-3940256099942544/1033173712',
    iosTest: 'ca-app-pub-3940256099942544/4411468910',
    androidLive: androidInterstitialId,
    iosLive: iosInterstitialId,
  );

  static String? get rewardedInterstitialId => _platformUnit(
    androidTest: 'ca-app-pub-3940256099942544/5354046379',
    iosTest: 'ca-app-pub-3940256099942544/6978759866',
    androidLive: androidRewardedInterstitialId,
    iosLive: iosRewardedInterstitialId,
  );

  static String? get nativeId => _platformUnit(
    androidTest: 'ca-app-pub-3940256099942544/2247696110',
    iosTest: 'ca-app-pub-3940256099942544/3986624511',
    androidLive: androidNativeId,
    iosLive: iosNativeId,
  );

  static String? get appOpenId => _platformUnit(
    androidTest: 'ca-app-pub-3940256099942544/9257395921',
    iosTest: 'ca-app-pub-3940256099942544/5575463023',
    androidLive: androidAppOpenId,
    iosLive: iosAppOpenId,
  );

  static String? _platformUnit({
    required String androidTest,
    required String iosTest,
    required String androidLive,
    required String iosLive,
  }) {
    if (kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }.contains(defaultTargetPlatform)) {
      return null;
    }
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!kReleaseMode) return android ? androidTest : iosTest;
    if (!android && !iosLiveConfigured) return null;
    final value = android ? androidLive : iosLive;
    return RegExp(r'^ca-app-pub-8502761848934138/\d{10}$').hasMatch(value)
        ? value
        : null;
  }
}
