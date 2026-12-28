import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// A real banner in a separate, non-interactive lane between game controls.
/// No placeholders impersonate ads, and a failed request never blocks play.
class GameBannerAd extends StatefulWidget {
  const GameBannerAd({super.key});

  @override
  State<GameBannerAd> createState() => _GameBannerAdState();
}

class _GameBannerAdState extends State<GameBannerAd> with WidgetsBindingObserver {
  final _service = RewardedAdsService.instance;
  final _diagnostics = AdDiagnostics();
  BannerAd? _ad;
  Timer? _timeout;
  bool _loading = false, _ready = false;
  bool _reserved = true;
  bool _visible = false;
  int _generation = 0;
  double _availableWidth = 0;
  DateTime? _lastAttempt;

  bool get _canLoad => mounted && _visible && _availableWidth >= AdSize.banner.width;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled && ModalRoute.isCurrentOf(context) == true;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _visible) unawaited(_load());
      });
    }
    _visible = visible;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.busy.addListener(_onAdFlowChanged);
  }

  void _onAdFlowChanged() {
    if (!_service.busy.value) unawaited(_afterAdFlow());
  }

  Future<void> _afterAdFlow() async {
    if (!mounted || _loading) return;
    if (_ad != null && !await _service.privacy.canRequestAds()) {
      if (mounted) _discard();
      return;
    }
    if (_ad == null) unawaited(_load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_afterAdFlow());
  }

  Future<void> _load() async {
    final id = AdMobConfig.bannerId;
    if (id == null || !_canLoad || _loading || _ad != null || _service.busy.value) {
      return;
    }
    if (_lastAttempt != null && DateTime.now().difference(_lastAttempt!) < const Duration(seconds: 20)) {
      return;
    }
    // Throttle the whole attempt, including consent failures. Otherwise two
    // mounted slots can repeatedly wake each other via the shared busy flag.
    _lastAttempt = DateTime.now();
    _loading = true;
    if (!_reserved) setState(() => _reserved = true);
    final generation = _generation;
    try {
      if (!await _service.prepareBanner(canLoad: () => _canLoad && generation == _generation)) {
        return;
      }
      if (!_canLoad || generation != _generation) return;
      final ad = BannerAd(
        adUnitId: id,
        size: AdSize.banner,
        request: const AdRequest(nonPersonalizedAds: true),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted || generation != _generation || !identical(_ad, ad)) {
              unawaited(ad.dispose().catchError((Object _) {}));
              return;
            }
            _timeout?.cancel();
            setState(() => _ready = true);
          },
          onAdFailedToLoad: (ad, error) {
            _diagnostics.record(AdStage.loading, '${error.domain}/${error.code}', error.message);
            if (mounted && identical(_ad, ad)) {
              _discard();
            } else {
              unawaited(ad.dispose().catchError((Object _) {}));
            }
          },
        ),
      );
      _ad = ad;
      _timeout = Timer(const Duration(seconds: 25), () {
        if (mounted && identical(_ad, ad) && !_ready) _discard();
      });
      await ad.load();
    } catch (error) {
      _diagnostics.exception(AdStage.loading, error);
      if (mounted) _discard();
    } finally {
      _loading = false;
      if (mounted && _ad == null && _reserved) setState(() => _reserved = false);
    }
  }

  void _discard() {
    _generation++;
    _timeout?.cancel();
    final old = _ad;
    setState(() {
      _ad = null;
      _ready = false;
      _reserved = false;
    });
    // First remove the platform view from the widget tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (old != null) unawaited(old.dispose().catchError((Object _) {}));
    });
  }

  @override
  void dispose() {
    _generation++;
    _timeout?.cancel();
    _service.busy.removeListener(_onAdFlowChanged);
    WidgetsBinding.instance.removeObserver(this);
    final ad = _ad;
    if (ad != null) unawaited(ad.dispose().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AdMobConfig.bannerId == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_availableWidth != constraints.maxWidth) {
          _availableWidth = constraints.maxWidth;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_load());
          });
        }
        final ad = _ad;
        if (_availableWidth < AdSize.banner.width) {
          return const SizedBox.shrink();
        }
        final labelHeight = MediaQuery.textScalerOf(context).scale(12);
        if (!_ready || ad == null) {
          // Reserve space before loading so an arriving ad cannot replace a
          // cell under the player's finger. Failures collapse this empty lane.
          return SizedBox(height: _reserved ? 87 + labelHeight : 0);
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: labelHeight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'ads.bannerLabel'.tr(),
                    style: const TextStyle(color: Colors.white60, fontSize: 10, height: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              ValueListenableBuilder<bool>(
                valueListenable: _service.busy,
                builder: (_, busy, _) => IgnorePointer(
                  ignoring: busy,
                  child: SizedBox(
                    width: ad.size.width.toDouble(),
                    height: ad.size.height.toDouble(),
                    child: AdWidget(ad: ad),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
