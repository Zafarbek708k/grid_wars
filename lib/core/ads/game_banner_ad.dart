import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'ad_slot.dart';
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
  BannerAd? _ad;
  bool _loading = false;
  bool _reload = false;
  bool _reserved = true;
  bool _visible = false;
  int _adRevision = 0;
  double _availableWidth = 0;

  bool get _canLoad => mounted && _visible && _availableWidth >= AdSize.banner.width && !_service.busy.value;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.busy.addListener(_onAdFlowChanged);
    _service.online.addListener(_onConnection);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled && ModalRoute.isCurrentOf(context) == true;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onAdFlowChanged());
    }
    _visible = visible;
  }

  void _onConnection() {
    if (_service.online.value) unawaited(_load(retry: true));
  }

  void _onAdFlowChanged() {
    if (mounted && !_service.busy.value) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final old = _ad;
    if (old != null) {
      if (_adRevision == _service.consentRevision && await _service.privacy.canRequestAds()) return;
      if (!mounted || !identical(old, _ad)) return;
      setState(() => _ad = null);
      // Detach the native view before releasing its ad.
      WidgetsBinding.instance.addPostFrameCallback((_) => disposeAd(old));
    }
    await _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onAdFlowChanged();
  }

  Future<void> _load({bool retry = false}) async {
    if (!_canLoad || _ad != null || AdMobConfig.bannerId == null) return;
    if (_loading) {
      _reload |= retry;
      return;
    }
    _loading = true;
    final revision = _service.consentRevision;
    bool canMount() => _canLoad && revision == _service.consentRevision;
    if (!_reserved && _service.online.value) setState(() => _reserved = true);
    try {
      final ad = await _service.takeBanner(canMount, retry: retry);
      if (ad == null) return;
      if (!canMount()) {
        disposeAd(ad);
        return;
      }
      setState(() {
        _ad = ad;
        _adRevision = revision;
      });
      // Keep one spare for the next placement, including a direct tab switch.
      unawaited(_service.preloadBanner());
    } catch (error) {
      _service.diagnostics.exception(AdStage.loading, error);
    } finally {
      _loading = false;
      final retryLoad = _reload;
      _reload = false;
      if (mounted && _ad == null) {
        if (retryLoad || revision != _service.consentRevision) {
          unawaited(_load(retry: retryLoad));
        } else if (_reserved) {
          setState(() => _reserved = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _service.busy.removeListener(_onAdFlowChanged);
    _service.online.removeListener(_onConnection);
    WidgetsBinding.instance.removeObserver(this);
    final ad = _ad;
    if (ad != null) disposeAd(ad);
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
        if (ad == null) {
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
                    child: AdWidget(key: ObjectKey(ad), ad: ad),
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
