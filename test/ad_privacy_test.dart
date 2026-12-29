import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grid_wars/core/ads/ad_diagnostics.dart';
import 'package:grid_wars/core/ads/ad_privacy.dart';

class _ConsentInfo implements ConsentInformation {
  bool refreshSucceeds = false;
  bool allowed = false;
  bool missingPlugin = false;
  int updates = 0;

  @override
  void requestConsentInfoUpdate(
    ConsentRequestParameters params,
    OnConsentInfoUpdateSuccessListener successListener,
    OnConsentInfoUpdateFailureListener failureListener,
  ) {
    updates++;
    refreshSucceeds
        ? successListener()
        : failureListener(FormError(errorCode: 3, message: 'Publisher has no configured forms.'));
  }

  @override
  Future<bool> canRequestAds() async {
    if (missingPlugin) throw MissingPluginException();
    return allowed;
  }

  @override
  Future<ConsentStatus> getConsentStatus() async {
    if (missingPlugin) throw MissingPluginException();
    return ConsentStatus.notRequired;
  }

  @override
  Future<PrivacyOptionsRequirementStatus> getPrivacyOptionsRequirementStatus() async =>
      PrivacyOptionsRequirementStatus.notRequired;
  @override
  Future<bool> isConsentFormAvailable() async => false;
  @override
  Future<void> reset() async {}
}

void main() {
  late ConsentInformation original;
  late _ConsentInfo info;
  late AdDiagnostics diagnostics;
  late AdPrivacy privacy;

  setUp(() {
    original = ConsentInformation.instance;
    info = _ConsentInfo();
    ConsentInformation.instance = info;
    diagnostics = AdDiagnostics();
    privacy = AdPrivacy(diagnostics: diagnostics);
  });
  tearDown(() {
    ConsentInformation.instance = original;
    privacy.requiredOptions.dispose();
  });

  test('preloads reuse the launch refresh and still check current UMP permission', () async {
    info.refreshSucceeds = true;
    await privacy.refresh();
    await Future.wait([privacy.refreshForAds(), privacy.refreshForAds()]);
    expect(info.updates, 1);
    expect(await privacy.canRequestAds(), isFalse);
    info.allowed = true;
    expect(await privacy.canRequestAds(), isTrue);
  });

  test('a failed background refresh can recover on reconnect', () async {
    expect(await privacy.refreshForAds(), isFalse);
    info.refreshSucceeds = true;
    expect(await privacy.refreshForAds(), isTrue);
    expect(info.updates, 2);
  });

  test('a failed refresh may reuse permission only when UMP explicitly allows it', () async {
    info.allowed = true;
    expect(await privacy.ensureConsent(() => true), isTrue);
    expect(info.updates, 1);
  });

  test('publisher configuration errors do not bypass SDK permission', () async {
    expect(await privacy.ensureConsent(() => true), isFalse);
    expect(diagnostics.lastFailure?.stage, AdStage.consent);
    expect(diagnostics.lastFailure?.code, '3');
  });

  test('a successful refresh alone is not authorization to request ads', () async {
    info.refreshSucceeds = true;
    expect(await privacy.ensureConsent(() => true), isFalse);
    expect(diagnostics.lastFailure?.code, 'not_allowed');
  });

  test('missing native plugin is diagnosed without throwing out of the flow', () async {
    info.missingPlugin = true;
    expect(await privacy.ensureConsent(() => true), isFalse);
    expect(diagnostics.lastFailure?.stage, AdStage.plugin);
    expect(diagnostics.lastFailure?.code, 'missing_plugin');
  });

  test('leaving the game cancels the flow even with SDK permission', () async {
    info.refreshSucceeds = true;
    info.allowed = true;
    expect(await privacy.ensureConsent(() => false), isFalse);
  });
}
