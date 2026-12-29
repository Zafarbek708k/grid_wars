import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'ad_loaders.dart';
import 'ad_privacy.dart';
import 'ad_slot.dart';
import 'admob_config.dart';

enum RewardedResult { earned, skipped, unavailable, cancelled, busy }

/// Background loads share SDK setup. Only an explicit full-screen flow or
/// privacy form owns [busy], so prefetching never disables the gift buttons.
class RewardedAdsService {
  RewardedAdsService._();
  static final instance = RewardedAdsService._();
  final busy = ValueNotifier(false);
  final online = ValueNotifier(true);
  final diagnostics = AdDiagnostics();
  late final privacy = AdPrivacy(diagnostics: diagnostics);
  late final _loaders = AdLoaders(diagnostics);
  final _small = AdSlot<RewardedAd>();
  final _large = AdSlot<RewardedInterstitialAd>();
  final _banner = AdSlot<BannerAd>();
  Future<InitializationStatus>? _initialization;
  int _consentRevision = 0;
  int _cacheRevision = 0;
  int get consentRevision => _consentRevision;

  bool _foreground() => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  Future<InitializationStatus> _configureSdk() async {
    try {
      await MobileAds.instance
          .updateRequestConfiguration(
            RequestConfiguration(
              maxAdContentRating: MaxAdContentRating.g,
              ageRestrictedTreatment: AgeRestrictedTreatment.child,
              testDeviceIds: AdMobConfig.testDeviceIds,
            ),
          )
          .timeout(const Duration(seconds: 3));
      return await MobileAds.instance.initialize();
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    // A caller timeout does not cancel native initialization.
    await (_initialization ??= _configureSdk()).timeout(const Duration(seconds: 12));
  }

  /// No consent form is ever shown by a preload. Competing formats can
  /// await the same UMP refresh and SDK startup without blocking the UI.
  Future<bool> prepareAd({required String? adUnitId, required bool Function() canLoad}) async {
    final revision = _cacheRevision;
    bool allowed() => revision == _cacheRevision && !busy.value && _foreground() && canLoad();
    if (adUnitId == null || !allowed()) return false;
    try {
      await privacy.refreshForAds();
      if (!allowed() || !await privacy.canRequestAds() || !allowed()) return false;
      await _initialize();
      return allowed();
    } catch (error) {
      diagnostics.exception(AdStage.initialization, error);
      return false;
    }
  }

  Future<void> preloadBonuses({bool retry = false}) async {
    final small = AdMobConfig.rewardedId;
    final large = AdMobConfig.rewardedInterstitialId;
    if ((small == null || _small.ready) && (large == null || _large.ready)) return;
    if (!await prepareAd(adUnitId: small ?? large, canLoad: () => online.value)) return;
    await Future.wait([
      if (small != null) _small.fill(() => _loaders.rewarded(small), retry: retry),
      if (large != null) _large.fill(() => _loaders.largeReward(large), retry: retry),
    ]);
  }

  Future<void> preloadBanner({bool retry = false}) async {
    final id = AdMobConfig.bannerId;
    if (id == null || _banner.ready) return;
    if (!await prepareAd(adUnitId: id, canLoad: () => online.value)) return;
    await _banner.fill(() => _loaders.banner(id), retry: retry);
  }

  /// Reserve one unused banner across all placements. No BannerAd can be
  /// mounted on two routes, even during a quick tab or route transition.
  Future<BannerAd?> takeBanner(bool Function() canMount, {bool retry = false}) async {
    if (!_banner.ready && online.value) await preloadBanner(retry: retry);
    if (!_banner.ready || !canMount() || !_foreground() || busy.value) return null;
    if (!await privacy.canRequestAds() || !canMount() || !_foreground() || busy.value) return null;
    return _banner.take();
  }

  Future<RewardedResult> show({required bool Function() canShow, required bool Function() onEarned}) =>
      _show<RewardedAd>(
        unitId: AdMobConfig.rewardedId,
        slot: _small,
        load: _loaders.rewarded,
        canShow: canShow,
        onEarned: onEarned,
        present: (ad, callbacks, earned) {
          ad.fullScreenContentCallback = callbacks;
          return ad.show(onUserEarnedReward: (_, _) => earned());
        },
      );

  /// The caller shows the reward explanation and Skip option before this call.
  Future<RewardedResult> showRewardedInterstitial({
    required bool Function() canShow,
    required bool Function() onEarned,
  }) => _show<RewardedInterstitialAd>(
    unitId: AdMobConfig.rewardedInterstitialId,
    slot: _large,
    load: _loaders.largeReward,
    canShow: canShow,
    onEarned: onEarned,
    present: (ad, callbacks, earned) {
      ad.fullScreenContentCallback = callbacks;
      return ad.show(onUserEarnedReward: (_, _) => earned());
    },
  );

  Future<RewardedResult> _show<T extends Ad>({
    required String? unitId,
    required AdSlot<T> slot,
    required Future<T?> Function(String id) load,
    required bool Function() canShow,
    required bool Function() onEarned,
    required Future<void> Function(T, FullScreenContentCallback<T>, VoidCallback) present,
  }) async {
    if (unitId == null) return RewardedResult.unavailable;
    if (busy.value) return RewardedResult.busy;
    bool canPresent() => _foreground() && canShow();
    if (!canPresent()) return RewardedResult.cancelled;
    diagnostics.clear();
    busy.value = true;
    T? ad;
    var active = true;
    var stage = AdStage.consent;
    // Bound the combined cold path, not each separate network operation.
    // A visible consent form and ad always run until the user closes them.
    final wait = Stopwatch()..start();
    Future<R> bounded<R>(Future<R> operation) => operation.timeout(const Duration(seconds: 3) - wait.elapsed);
    try {
      // A ready ad still needs UMP authorization, but never a new network
      // refresh just to display it. Only the SDK can decide if it plays offline.
      if (!slot.ready && !online.value) return RewardedResult.unavailable;
      final refreshed = slot.ready || await bounded(privacy.refreshForAds());
      if (!await bounded(privacy.canRequestAds())) {
        _invalidate();
        if (!refreshed || !online.value) return RewardedResult.unavailable;
        wait.stop();
        if (!await privacy.ensureConsent(canPresent)) return RewardedResult.unavailable;
        wait.start();
      }
      if (!canPresent()) return RewardedResult.cancelled;
      if (!slot.ready) {
        if (!online.value) return RewardedResult.unavailable;
        stage = AdStage.initialization;
        await bounded(_initialize());
        if (!canPresent()) return RewardedResult.cancelled;
        if (!online.value && !slot.ready) return RewardedResult.unavailable;
        stage = AdStage.loading;
        // Join an in-flight request. A late load can serve the next tap,
        // but must never auto-present after this tap has timed out.
        await bounded(slot.fill(() => load(unitId), retry: true));
        if (!canPresent()) return RewardedResult.cancelled;
        if (!await bounded(privacy.canRequestAds())) {
          _invalidate();
          return RewardedResult.unavailable;
        }
      }
      if (!canPresent()) return RewardedResult.cancelled;
      ad = slot.take();
      if (ad == null) return RewardedResult.unavailable;
      stage = AdStage.presentation;
      final dismissed = Completer<RewardedResult>();
      var rewarded = false;
      var handled = false;
      final callbacks = FullScreenContentCallback<T>(
        onAdDismissedFullScreenContent: (_) {
          if (!dismissed.isCompleted) {
            dismissed.complete(rewarded ? RewardedResult.earned : RewardedResult.skipped);
          }
        },
        onAdFailedToShowFullScreenContent: (_, error) {
          diagnostics.record(AdStage.presentation, '${error.domain}/${error.code}', error.message);
          if (!dismissed.isCompleted) dismissed.complete(RewardedResult.unavailable);
        },
      );
      await present(ad, callbacks, () {
        if (!active || handled || dismissed.isCompleted) return;
        handled = true;
        // Native fullscreen content can temporarily pause the Flutter view.
        try {
          if (canShow()) rewarded = onEarned();
        } catch (error) {
          diagnostics.exception(AdStage.reward, error);
        }
      });
      return await dismissed.future;
    } catch (error) {
      diagnostics.exception(stage, error);
      return RewardedResult.unavailable;
    } finally {
      active = false;
      if (ad != null) disposeAd(ad);
      busy.value = false;
    }
  }

  void _invalidate() {
    _consentRevision++;
    clearPreloads();
  }

  void clearPreloads() {
    _cacheRevision++;
    _small.clear();
    _large.clear();
    _banner.clear();
  }

  Future<bool> showPrivacyOptions(bool Function() canPresent) async {
    if (!AdMobConfig.enabled || busy.value || !_foreground() || !canPresent()) return false;
    busy.value = true;
    _invalidate();
    try {
      return await privacy.showOptions(() => _foreground() && canPresent());
    } finally {
      busy.value = false;
    }
  }
}
