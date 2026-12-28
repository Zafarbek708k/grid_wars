import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// Preloads standard interstitials at result screens and shows them only at a
/// natural game break. Missed inventory never delays the player's next action.
class InterstitialAdsService {
  InterstitialAdsService._();
  static final instance = InterstitialAdsService._();

  final _ads = RewardedAdsService.instance;
  final _diagnostics = AdDiagnostics();
  InterstitialAd? _ad;
  bool _loading = false;
  int _breaksSinceAd = 0;
  DateTime? _lastShown;
  DateTime? _loadedAt;

  Future<void> preload() async {
    final id = AdMobConfig.interstitialId;
    if (id == null || _loading) return;
    final current = _ad;
    if (current != null &&
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) < const Duration(hours: 1)) {
      return;
    }
    if (current != null) {
      _ad = null;
      _loadedAt = null;
      unawaited(current.dispose().catchError((Object _) {}));
    }
    _loading = true;
    var accepting = true;
    final loaded = Completer<void>();
    try {
      if (!await _ads.prepareAd(adUnitId: id, canLoad: () => true)) return;
      if (_ads.busy.value) return;
      unawaited(
        InterstitialAd.load(
          adUnitId: id,
          request: const AdRequest(nonPersonalizedAds: true),
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (ad) {
              if (!accepting) {
                unawaited(ad.dispose().catchError((Object _) {}));
              } else {
                _ad = ad;
                _loadedAt = DateTime.now();
              }
              if (!loaded.isCompleted) loaded.complete();
            },
            onAdFailedToLoad: (error) {
              _diagnostics.record(
                AdStage.loading,
                '${error.domain}/${error.code}',
                error.message,
              );
              if (!loaded.isCompleted) loaded.complete();
            },
          ),
        ).catchError((Object error) {
          _diagnostics.exception(AdStage.loading, error);
          if (!loaded.isCompleted) loaded.complete();
        }),
      );
      await loaded.future.timeout(const Duration(seconds: 20));
    } catch (error) {
      _diagnostics.exception(AdStage.loading, error);
    } finally {
      accepting = false;
      _loading = false;
    }
  }

  Future<void> runAtNaturalBreak({
    required bool Function() canShow,
    required VoidCallback onContinue,
  }) async {
    _breaksSinceAd++;
    final now = DateTime.now();
    final cooldownPassed =
        _lastShown == null ||
        now.difference(_lastShown!) >= const Duration(minutes: 4);
    final shouldShow = _breaksSinceAd >= 3 && cooldownPassed;
    final ad = _ad;
    if (!shouldShow || ad == null || _ads.busy.value || !canShow()) {
      if (shouldShow) _breaksSinceAd = 0;
      onContinue();
      unawaited(preload());
      return;
    }

    _ad = null;
    _loadedAt = null;
    _breaksSinceAd = 0;
    _lastShown = now;
    _ads.busy.value = true;
    final closed = Completer<void>();
    var continued = false;
    void continueOnce() {
      if (continued) return;
      continued = true;
      onContinue();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (_) {
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (_, error) {
        _diagnostics.record(
          AdStage.presentation,
          '${error.domain}/${error.code}',
          error.message,
        );
        if (!closed.isCompleted) closed.complete();
      },
    );
    try {
      await ad.show();
      await closed.future;
    } catch (error) {
      _diagnostics.exception(AdStage.presentation, error);
    } finally {
      unawaited(ad.dispose().catchError((Object _) {}));
      _ads.busy.value = false;
      continueOnce();
      unawaited(preload());
    }
  }
}
