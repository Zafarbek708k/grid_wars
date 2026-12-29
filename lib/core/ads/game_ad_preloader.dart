import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../widgets/app_update_gate.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// Lifetime is tied to the game library, including the routes pushed above it.
/// No ad requests or forms are started by the splash screen.
class GameAdPreloader with WidgetsBindingObserver {
  static const _channel = EventChannel('gridarena/ad_network');
  final _ads = RewardedAdsService.instance;
  StreamSubscription<dynamic>? _network;
  Timer? _fallback;
  Timer? _renew;
  bool _active = false;
  bool _game = false;
  bool _home = true;

  void start() {
    if (_active ||
        (AdMobConfig.bannerId == null &&
            AdMobConfig.rewardedId == null &&
            AdMobConfig.rewardedInterstitialId == null)) {
      return;
    }
    _active = true;
    WidgetsBinding.instance.addObserver(this);
    _ads.busy.addListener(_onFlowChanged);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _ads.online.value = false;
      // An older native shell during hot restart may lack the channel.
      // Leave the final network decision to the SDK in that case.
      _fallback = Timer(const Duration(seconds: 2), () => _connection(true));
      _network = _channel.receiveBroadcastStream().distinct().listen(
        (value) => _connection(value == true),
        onError: (Object _) => _connection(true),
      );
    } else {
      _ads.online.value = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _warm());
  }

  void selectHome(bool selected) {
    if (_home == selected) return;
    _home = selected;
    if (selected) _warm();
  }

  void setGameVisible(bool visible) {
    _game = visible;
    _warm();
  }

  void _connection(bool connected) {
    if (!_active) return;
    _fallback?.cancel();
    _ads.online.value = connected;
    if (connected) _warm(retry: true);
  }

  void _onFlowChanged() {
    if (!_ads.busy.value) _warm();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _warm();
  }

  @override
  void didHaveMemoryPressure() => _ads.clearPreloads();

  void _warm({bool retry = false}) {
    if (!_active ||
        !_ads.online.value ||
        _ads.busy.value ||
        AppUpdateGate.requiredUpdateVisible ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }

    if (_game) {
      unawaited(_ads.preloadBonuses(retry: retry));
    } else if (_home) {
      unawaited(_ads.preloadBanner(retry: retry));
    }
    _renew ??= Timer.periodic(const Duration(minutes: 5), (_) => _warm());
  }

  void dispose() {
    if (!_active) return;
    _active = false;
    _fallback?.cancel();
    _renew?.cancel();
    unawaited(_network?.cancel());
    _ads.busy.removeListener(_onFlowChanged);
    WidgetsBinding.instance.removeObserver(this);
    _ads.clearPreloads();
  }
}
