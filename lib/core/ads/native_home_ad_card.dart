import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_diagnostics.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// A clearly labelled native template that occupies a full-width Home feed row.
/// A failed or unavailable request removes the row and leaves the game grid usable.
class NativeHomeAdCard extends StatefulWidget {
  const NativeHomeAdCard({super.key});

  @override
  State<NativeHomeAdCard> createState() => _NativeHomeAdCardState();
}

class _NativeHomeAdCardState extends State<NativeHomeAdCard>
    with WidgetsBindingObserver {
  final _service = RewardedAdsService.instance;
  final _diagnostics = AdDiagnostics();
  NativeAd? _ad;
  double _width = 0;
  bool _loading = false;
  bool _ready = false;
  bool _failed = false;
  Timer? _retry;
  Timer? _loadTimeout;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _failed) {
      _failed = false;
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final id = AdMobConfig.nativeId;
    if (id == null || _width < 320 || _loading || _ready || _failed) return;
    if (_service.busy.value) {
      _retry?.cancel();
      _retry = Timer(const Duration(milliseconds: 500), () {
        if (mounted) unawaited(_load());
      });
      return;
    }
    _loading = true;
    _failed = false;
    final generation = _generation;
    try {
      final allowed = await _service.prepareAd(
        adUnitId: id,
        canLoad: () => mounted && generation == _generation && _width >= 320,
      );
      if (!allowed || !mounted || generation != _generation) {
        _failed = true;
        return;
      }
      final ad = NativeAd(
        adUnitId: id,
        request: const AdRequest(nonPersonalizedAds: true),
        nativeTemplateStyle: NativeTemplateStyle(
          templateType: TemplateType.small,
          mainBackgroundColor: const Color(0xFF152234),
          cornerRadius: 18,
          primaryTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white,
            style: NativeTemplateFontStyle.bold,
            size: 15,
          ),
          secondaryTextStyle: NativeTemplateTextStyle(
            textColor: Color(0xFFB7CADB),
            style: NativeTemplateFontStyle.normal,
            size: 12,
          ),
          callToActionTextStyle: NativeTemplateTextStyle(
            textColor: Color(0xFF0D2232),
            backgroundColor: Color(0xFF80D5FF),
            style: NativeTemplateFontStyle.bold,
            size: 13,
          ),
        ),
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            if (!mounted || generation != _generation || !identical(_ad, ad)) {
              unawaited(ad.dispose().catchError((Object _) {}));
              return;
            }
            _loadTimeout?.cancel();
            setState(() {
              _ready = true;
              _failed = false;
            });
          },
          onAdFailedToLoad: (ad, error) {
            _loadTimeout?.cancel();
            _diagnostics.record(
              AdStage.loading,
              '${error.domain}/${error.code}',
              error.message,
            );
            if (identical(_ad, ad)) {
              _ad = null;
              _ready = false;
              _failed = true;
              if (mounted) setState(() {});
            }
            unawaited(ad.dispose().catchError((Object _) {}));
          },
        ),
      );
      _ad = ad;
      _loadTimeout = Timer(const Duration(seconds: 25), () {
        if (!mounted || _ready || !identical(_ad, ad)) return;
        _ad = null;
        _failed = true;
        _loading = false;
        unawaited(ad.dispose().catchError((Object _) {}));
        setState(() {});
      });
      await ad.load();
    } catch (error) {
      _diagnostics.exception(AdStage.loading, error);
      _failed = true;
      final ad = _ad;
      _ad = null;
      if (ad != null) unawaited(ad.dispose().catchError((Object _) {}));
    } finally {
      _loading = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _generation++;
    _retry?.cancel();
    _loadTimeout?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    final ad = _ad;
    if (ad != null) unawaited(ad.dispose().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AdMobConfig.nativeId == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_width != constraints.maxWidth) {
          _width = constraints.maxWidth;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_load());
          });
        }
        if (_width < 320 || _failed) return const SizedBox.shrink();
        final ad = _ad;
        if (!_ready || ad == null) {
          return Container(
            height: 134,
            decoration: BoxDecoration(
              color: const Color(0xFF152234),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF40536A)),
            ),
            alignment: Alignment.center,
            child: _loading
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF80D5FF),
                    ),
                  )
                : const SizedBox.shrink(),
          );
        }
        return Container(
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
          decoration: BoxDecoration(
            color: const Color(0xFF152234),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF647E98)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ads.nativeLabel'.tr(),
                textAlign: TextAlign.start,
                style: const TextStyle(
                  color: Color(0xFFB7CADB),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 100,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _service.busy,
                  builder: (_, busy, _) => IgnorePointer(
                    ignoring: busy,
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
