import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'admob_config.dart';
import 'ad_privacy.dart';
import 'ad_diagnostics.dart';

enum RewardedResult { earned, skipped, unavailable, cancelled, busy }

/// Shared initialization and privacy gate. Nothing blocks app startup.
/// Full-screen flows remain explicit and exclusive app-wide.
class RewardedAdsService {
  RewardedAdsService._();
  static final instance = RewardedAdsService._();
  final busy = ValueNotifier(false);
  final diagnostics = AdDiagnostics();
  late final privacy = AdPrivacy(diagnostics: diagnostics);
  Future<InitializationStatus>? _initialization;

  bool _foreground() =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  Future<void> _initialize() async {
    if (_initialization == null) {
      // GridArena includes family audiences. Apply conservative content and
      // age treatment before initialization and use non-personalized requests.
      await MobileAds.instance
          .updateRequestConfiguration(
            RequestConfiguration(
              maxAdContentRating: MaxAdContentRating.g,
              ageRestrictedTreatment: AgeRestrictedTreatment.child,
              testDeviceIds: AdMobConfig.testDeviceIds,
            ),
          )
          .timeout(const Duration(seconds: 3));
      _initialization = MobileAds.instance.initialize();
    }
    try {
      await _initialization!.timeout(const Duration(seconds: 12));
    } on TimeoutException {
      // SDK initialization itself is not cancelled by timeout. Keep its future
      // so a retry cannot start another initialization concurrently.
      rethrow;
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<RewardedResult> show({
    required bool Function() canShow,
    required bool Function() onEarned,
  }) async {
    final unitId = AdMobConfig.rewardedId;
    if (unitId == null) return RewardedResult.unavailable;
    if (busy.value) return RewardedResult.busy;
    if (!_foreground() || !canShow()) return RewardedResult.cancelled;
    diagnostics.clear();
    busy.value = true;
    RewardedAd? ad;
    var stage = AdStage.consent;
    try {
      bool canPresent() => _foreground() && canShow();
      if (!await privacy.ensureConsent(canPresent)) {
        return RewardedResult.unavailable;
      }
      if (!canPresent()) return RewardedResult.cancelled;
      stage = AdStage.initialization;
      await _initialize();
      if (!canPresent()) return RewardedResult.cancelled;
      stage = AdStage.loading;
      ad = await _load(unitId);
      if (ad == null) return RewardedResult.unavailable;
      if (!canPresent()) return RewardedResult.cancelled;
      stage = AdStage.presentation;
      final dismissed = Completer<RewardedResult>();
      var rewarded = false;
      var rewardCallbackHandled = false;
      ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
        onAdDismissedFullScreenContent: (_) {
          if (!dismissed.isCompleted) {
            dismissed.complete(
              rewarded ? RewardedResult.earned : RewardedResult.skipped,
            );
          }
        },
        onAdFailedToShowFullScreenContent: (_, error) {
          diagnostics.record(
            AdStage.presentation,
            '${error.domain}/${error.code}',
            error.message,
          );
          if (!dismissed.isCompleted) {
            dismissed.complete(RewardedResult.unavailable);
          }
        },
      );
      await ad.show(
        onUserEarnedReward: (_, _) {
          if (rewardCallbackHandled || dismissed.isCompleted) return;
          rewardCallbackHandled = true;
          // Lifecycle can be inactive while native ad content is up. Validate
          // the original run/route here, rather than requiring resumed state.
          try {
            if (canShow()) rewarded = onEarned();
          } catch (error) {
            diagnostics.exception(AdStage.reward, error);
          }
        },
      );
      return await dismissed.future;
    } catch (error) {
      diagnostics.exception(stage, error);
      return RewardedResult.unavailable;
    } finally {
      if (ad != null) unawaited(ad.dispose().catchError((Object _) {}));
      busy.value = false;
    }
  }

  /// Uses the rewarded-interstitial format only after a caller has shown an
  /// explicit reward explanation and an opt-out action.
  Future<RewardedResult> showRewardedInterstitial({
    required bool Function() canShow,
    required bool Function() onEarned,
  }) async {
    final unitId = AdMobConfig.rewardedInterstitialId;
    if (unitId == null) return RewardedResult.unavailable;
    if (busy.value) return RewardedResult.busy;
    if (!_foreground() || !canShow()) return RewardedResult.cancelled;
    diagnostics.clear();
    busy.value = true;
    RewardedInterstitialAd? ad;
    var stage = AdStage.consent;
    try {
      bool canPresent() => _foreground() && canShow();
      if (!await privacy.ensureConsent(canPresent)) {
        return RewardedResult.unavailable;
      }
      if (!canPresent()) return RewardedResult.cancelled;
      stage = AdStage.initialization;
      await _initialize();
      if (!canPresent()) return RewardedResult.cancelled;
      stage = AdStage.loading;
      ad = await _loadRewardedInterstitial(unitId);
      if (ad == null) return RewardedResult.unavailable;
      if (!canPresent()) return RewardedResult.cancelled;

      stage = AdStage.presentation;
      final dismissed = Completer<RewardedResult>();
      var rewarded = false;
      var rewardCallbackHandled = false;
      ad.fullScreenContentCallback =
          FullScreenContentCallback<RewardedInterstitialAd>(
            onAdDismissedFullScreenContent: (_) {
              if (!dismissed.isCompleted) {
                dismissed.complete(
                  rewarded ? RewardedResult.earned : RewardedResult.skipped,
                );
              }
            },
            onAdFailedToShowFullScreenContent: (_, error) {
              diagnostics.record(
                AdStage.presentation,
                '${error.domain}/${error.code}',
                error.message,
              );
              if (!dismissed.isCompleted) {
                dismissed.complete(RewardedResult.unavailable);
              }
            },
          );
      await ad.show(
        onUserEarnedReward: (_, _) {
          if (rewardCallbackHandled || dismissed.isCompleted) return;
          rewardCallbackHandled = true;
          try {
            if (canShow()) rewarded = onEarned();
          } catch (error) {
            diagnostics.exception(AdStage.reward, error);
          }
        },
      );
      return await dismissed.future;
    } catch (error) {
      diagnostics.exception(stage, error);
      return RewardedResult.unavailable;
    } finally {
      if (ad != null) unawaited(ad.dispose().catchError((Object _) {}));
      busy.value = false;
    }
  }

  /// Inline banners never open a consent form automatically. If UMP needs a
  /// choice, the explicit gift/privacy flow collects it before a later retry.
  Future<bool> prepareBanner({required bool Function() canLoad}) async {
    return prepareAd(adUnitId: AdMobConfig.bannerId, canLoad: canLoad);
  }

  /// Prepares an inline or preloaded format without ever showing a consent
  /// form by itself. A missing network/consent result simply disables the ad.
  Future<bool> prepareAd({
    required String? adUnitId,
    required bool Function() canLoad,
  }) async {
    if (adUnitId == null || busy.value || !_foreground() || !canLoad()) {
      return false;
    }
    busy.value = true;
    try {
      await privacy.refresh();
      if (!canLoad() || !_foreground() || !await privacy.canRequestAds()) {
        return false;
      }
      await _initialize();
      return canLoad() && _foreground();
    } catch (error) {
      diagnostics.exception(AdStage.initialization, error);
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<RewardedAd?> _load(String unitId) async {
    final result = Completer<RewardedAd?>();
    var accepting = true;
    try {
      unawaited(
        RewardedAd.load(
          adUnitId: unitId,
          request: const AdRequest(nonPersonalizedAds: true),
          rewardedAdLoadCallback: RewardedAdLoadCallback(
            onAdLoaded: (ad) {
              if (!accepting || result.isCompleted) {
                unawaited(ad.dispose().catchError((Object _) {}));
              } else {
                result.complete(ad);
              }
            },
            onAdFailedToLoad: (error) {
              diagnostics.record(
                AdStage.loading,
                '${error.domain}/${error.code}',
                error.message,
              );
              if (!result.isCompleted) result.complete(null);
            },
          ),
        ).catchError((Object error) {
          diagnostics.exception(AdStage.loading, error);
          if (!result.isCompleted) result.complete(null);
        }),
      );
      return await result.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          diagnostics.record(
            AdStage.loading,
            'timeout',
            'The rewarded ad did not finish loading.',
          );
          return null;
        },
      );
    } finally {
      accepting = false;
    }
  }

  Future<RewardedInterstitialAd?> _loadRewardedInterstitial(
    String unitId,
  ) async {
    final result = Completer<RewardedInterstitialAd?>();
    var accepting = true;
    try {
      unawaited(
        RewardedInterstitialAd.load(
          adUnitId: unitId,
          request: const AdRequest(nonPersonalizedAds: true),
          rewardedInterstitialAdLoadCallback:
              RewardedInterstitialAdLoadCallback(
                onAdLoaded: (ad) {
                  if (!accepting || result.isCompleted) {
                    unawaited(ad.dispose().catchError((Object _) {}));
                  } else {
                    result.complete(ad);
                  }
                },
                onAdFailedToLoad: (error) {
                  diagnostics.record(
                    AdStage.loading,
                    '${error.domain}/${error.code}',
                    error.message,
                  );
                  if (!result.isCompleted) result.complete(null);
                },
              ),
        ).catchError((Object error) {
          diagnostics.exception(AdStage.loading, error);
          if (!result.isCompleted) result.complete(null);
        }),
      );
      return await result.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          diagnostics.record(
            AdStage.loading,
            'timeout',
            'The rewarded interstitial did not finish loading.',
          );
          return null;
        },
      );
    } finally {
      accepting = false;
    }
  }

  Future<bool> showPrivacyOptions(bool Function() canPresent) async {
    if (!AdMobConfig.enabled || busy.value || !_foreground() || !canPresent()) {
      return false;
    }
    busy.value = true;
    try {
      return await privacy.showOptions(() => _foreground() && canPresent());
    } finally {
      busy.value = false;
    }
  }
}
