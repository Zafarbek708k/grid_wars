import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_diagnostics.dart';
import 'admob_config.dart';

/// Consent refresh is best-effort and never a startup dependency.
/// Forms are shown only inside an explicitly requested bonus/privacy flow.
class AdPrivacy {
  AdPrivacy({required this.diagnostics});
  final AdDiagnostics diagnostics;
  final requiredOptions = ValueNotifier(false);
  Future<bool>? _pendingRefresh;
  bool _updatedThisLaunch = false;

  // Reuse a successful launch update, never a locally inferred permission.
  // Each ad must still pass UMP's canRequestAds check.
  Future<bool> refreshForAds() => _pendingRefresh ?? (_updatedThisLaunch ? Future.value(true) : refresh());

  Future<bool> refresh() => _pendingRefresh ??= _refresh().whenComplete(() => _pendingRefresh = null);

  Future<bool> _refresh() async {
    try {
      // This awaited call also checks that the plugin channel is available
      // before invoking the SDK's callback-based (void) consent update API.
      await ConsentInformation.instance.getConsentStatus().timeout(const Duration(seconds: 3));
      final updated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(
          consentDebugSettings: AdMobConfig.testDeviceIds.isEmpty
              ? null
              : ConsentDebugSettings(
                  testIdentifiers: AdMobConfig.testDeviceIds,
                  debugGeography: AdMobConfig.debugConsentRegion == 'eea' ? DebugGeography.debugGeographyEea : null,
                ),
        ),
        () {
          if (!updated.isCompleted) updated.complete(true);
        },
        (error) {
          diagnostics.record(AdStage.consent, '${error.errorCode}', error.message);
          if (!updated.isCompleted) updated.complete(false);
        },
      );
      final ok = await updated.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          diagnostics.record(AdStage.consent, 'timeout', 'Consent information update timed out.');
          return false;
        },
      );
      await _refreshOptions();
      _updatedThisLaunch = ok;
      return ok;
    } catch (error) {
      diagnostics.exception(AdStage.consent, error);
      return false;
    }
  }

  Future<void> _refreshOptions() async {
    final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus().timeout(
      const Duration(seconds: 3),
    );
    requiredOptions.value = status == PrivacyOptionsRequirementStatus.required;
  }

  Future<bool> ensureConsent(bool Function() canPresent) async {
    try {
      final refreshed = await refreshForAds();
      if (!canPresent()) return false;
      if (!refreshed) {
        // Google's UMP flow allows its own cached permission after a failed
        // refresh. Never infer permission from a locally stored boolean.
        return await _canRequestAds();
      }
      final status = await ConsentInformation.instance.getConsentStatus().timeout(const Duration(seconds: 3));
      if (status == ConsentStatus.required) {
        final form = await _loadForm();
        if (form == null) return false;
        try {
          if (!canPresent()) return false;
          final closed = Completer<bool>();
          form.show((error) {
            if (error != null) {
              diagnostics.record(AdStage.consent, '${error.errorCode}', error.message);
            }
            if (!closed.isCompleted) closed.complete(error == null);
          });
          // Once a native form is visible, keep this flow exclusive until it
          // closes. A timer must not allow a second form/ad over the first.
          if (!await closed.future) return false;
        } finally {
          unawaited(form.dispose().catchError((Object _) {}));
        }
      }
      await _refreshOptions();
      final allowed = await _canRequestAds();
      if (!allowed && diagnostics.lastFailure == null) {
        diagnostics.record(
          AdStage.consent,
          'not_allowed',
          'UMP has not authorized ad requests. Check Privacy & messaging in AdMob.',
        );
      }
      return allowed;
    } catch (error) {
      diagnostics.exception(AdStage.consent, error);
      return false;
    }
  }

  Future<bool> _canRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds().timeout(const Duration(seconds: 3));
    } catch (error) {
      diagnostics.exception(AdStage.consent, error);
      return false;
    }
  }

  /// Uses UMP's permission, never a locally inferred consent flag.
  Future<bool> canRequestAds() => _canRequestAds();

  Future<ConsentForm?> _loadForm() async {
    final result = Completer<ConsentForm?>();
    var accepting = true;
    try {
      ConsentForm.loadConsentForm(
        (form) {
          if (!accepting || result.isCompleted) {
            unawaited(form.dispose().catchError((Object _) {}));
          } else {
            result.complete(form);
          }
        },
        (error) {
          diagnostics.record(AdStage.consent, '${error.errorCode}', error.message);
          if (!result.isCompleted) result.complete(null);
        },
      );
      return await result.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          diagnostics.record(AdStage.consent, 'form_timeout', 'Consent form could not be loaded.');
          return null;
        },
      );
    } finally {
      accepting = false;
    }
  }

  Future<bool> showOptions(bool Function() canPresent) async {
    try {
      if (!await refresh() || !requiredOptions.value || !canPresent()) {
        return false;
      }
      var ok = false;
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) {
          diagnostics.record(AdStage.consent, '${error.errorCode}', error.message);
        }
        ok = error == null;
      });
      await _refreshOptions();
      return ok;
    } catch (error) {
      diagnostics.exception(AdStage.consent, error);
      return false;
    }
  }
}
