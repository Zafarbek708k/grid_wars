import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'ad_slot.dart';

/// Complete only when the SDK confirms that the creative has loaded. The
/// plugin's load() future by itself just acknowledges starting the request.
class AdLoaders {
  AdLoaders(this.diagnostics);
  final AdDiagnostics diagnostics;
  static const _request = AdRequest(nonPersonalizedAds: true);

  Future<RewardedAd?> rewarded(String id) => _load<RewardedAd>(
    (loaded, failed) => RewardedAd.load(
      adUnitId: id,
      request: _request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: loaded, onAdFailedToLoad: failed),
    ),
  );

  Future<RewardedInterstitialAd?> largeReward(String id) => _load<RewardedInterstitialAd>(
    (loaded, failed) => RewardedInterstitialAd.load(
      adUnitId: id,
      request: _request,
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: loaded,
        onAdFailedToLoad: failed,
      ),
    ),
  );

  Future<T?> _load<T extends Ad>(
    Future<void> Function(void Function(T) loaded, void Function(LoadAdError) failed) start,
  ) async {
    final result = Completer<T?>();
    void failed(LoadAdError error) {
      if (result.isCompleted) return;
      diagnostics.record(AdStage.loading, '${error.domain}/${error.code}', error.message);
      result.complete(null);
    }

    try {
      unawaited(
        start((ad) {
          if (result.isCompleted) {
            disposeAd(ad);
          } else {
            result.complete(ad);
          }
        }, failed).catchError((Object error) {
          if (result.isCompleted) return;
          diagnostics.exception(AdStage.loading, error);
          result.complete(null);
        }),
      );
      return await result.future.timeout(const Duration(seconds: 20));
    } catch (error) {
      if (!result.isCompleted) result.complete(null);
      diagnostics.exception(AdStage.loading, error);
      return null;
    }
  }

  Future<BannerAd?> banner(String id) async {
    final result = Completer<bool>();
    BannerAd? ad;
    try {
      ad = BannerAd(
        adUnitId: id,
        size: AdSize.banner,
        request: _request,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (!result.isCompleted) result.complete(true);
          },
          onAdFailedToLoad: (_, error) {
            // A later auto-refresh must not dispose a mounted AdWidget.
            if (result.isCompleted) return;
            diagnostics.record(AdStage.loading, '${error.domain}/${error.code}', error.message);
            result.complete(false);
          },
        ),
      );
      unawaited(
        ad.load().catchError((Object error) {
          if (result.isCompleted) return;
          diagnostics.exception(AdStage.loading, error);
          result.complete(false);
        }),
      );
      if (await result.future.timeout(const Duration(seconds: 20))) return ad;
    } catch (error) {
      if (!result.isCompleted) result.complete(false);
      diagnostics.exception(AdStage.loading, error);
    }
    if (ad != null) disposeAd(ad);
    return null;
  }
}
