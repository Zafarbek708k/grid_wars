import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../widgets/app_update_gate.dart';
import 'ad_diagnostics.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// App-open ads are loaded after Home is available and shown only after the
/// app returns from the background while the Home tab is still visible.
class AppOpenAdsService with WidgetsBindingObserver {
  AppOpenAdsService._();
  static final instance = AppOpenAdsService._();

  final RouteObserver<PageRoute<dynamic>> routeObserver =
      RouteObserver<PageRoute<dynamic>>();
  final _ads = RewardedAdsService.instance;
  final _diagnostics = AdDiagnostics();
  AppOpenAd? _ad;
  DateTime? _loadedAt;
  DateTime? _lastShown;
  bool _started = false;
  bool _mainRouteVisible = false;
  bool _homeTabSelected = false;
  bool _wasBackgrounded = false;
  bool _loading = false;
  bool _showing = false;

  bool get _canLoad =>
      _mainRouteVisible &&
      _homeTabSelected &&
      !AppUpdateGate.requiredUpdateVisible &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  bool get _canShow => _canLoad && !_ads.busy.value && !_showing;

  void start() {
    if (_started || AdMobConfig.appOpenId == null) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void setMainRouteVisible(bool visible) {
    _mainRouteVisible = visible;
    if (visible) unawaited(preload());
  }

  void setHomeTabSelected(bool selected) {
    _homeTabSelected = selected;
    if (selected && _mainRouteVisible) unawaited(preload());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
      return;
    }
    if (state != AppLifecycleState.resumed || !_wasBackgrounded) {
      return;
    }
    _wasBackgrounded = false;
    unawaited(_showIfAvailable());
  }

  Future<void> preload() async {
    final id = AdMobConfig.appOpenId;
    if (id == null || !_canLoad || _loading || _ad != null || _ads.busy.value) {
      return;
    }
    _loading = true;
    var accepting = true;
    final loaded = Completer<void>();
    try {
      if (!await _ads.prepareAd(
        adUnitId: id,
        canLoad: () => _canLoad && accepting,
      )) {
        return;
      }
      if (!_canLoad || !accepting) {
        return;
      }
      unawaited(
        AppOpenAd.load(
          adUnitId: id,
          request: const AdRequest(nonPersonalizedAds: true),
          adLoadCallback: AppOpenAdLoadCallback(
            onAdLoaded: (ad) {
              if (!accepting || !_canLoad) {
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
      await loaded.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () => _diagnostics.record(
          AdStage.loading,
          'timeout',
          'The app-open ad did not finish loading.',
        ),
      );
    } catch (error) {
      _diagnostics.exception(AdStage.loading, error);
    } finally {
      accepting = false;
      _loading = false;
    }
  }

  Future<void> _showIfAvailable() async {
    if (!_canShow) {
      return;
    }
    if (_lastShown != null &&
        DateTime.now().difference(_lastShown!) < const Duration(minutes: 30)) {
      return;
    }
    final loadedAt = _loadedAt;
    final ad = _ad;
    if (ad == null) {
      unawaited(preload());
      return;
    }
    if (loadedAt == null ||
        DateTime.now().difference(loadedAt) >= const Duration(hours: 4)) {
      _ad = null;
      _loadedAt = null;
      unawaited(ad.dispose().catchError((Object _) {}));
      unawaited(preload());
      return;
    }
    if (!await _ads.privacy.canRequestAds() || !_canShow) return;

    _ad = null;
    _loadedAt = null;
    _lastShown = DateTime.now();
    _showing = true;
    _ads.busy.value = true;
    final dismissed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdDismissedFullScreenContent: (_) {
        if (!dismissed.isCompleted) dismissed.complete();
      },
      onAdFailedToShowFullScreenContent: (_, error) {
        _diagnostics.record(
          AdStage.presentation,
          '${error.domain}/${error.code}',
          error.message,
        );
        if (!dismissed.isCompleted) dismissed.complete();
      },
    );
    try {
      await ad.show();
      await dismissed.future;
    } catch (error) {
      _diagnostics.exception(AdStage.presentation, error);
    } finally {
      _showing = false;
      _ads.busy.value = false;
      unawaited(ad.dispose().catchError((Object _) {}));
      if (_canLoad) unawaited(preload());
    }
  }
}
