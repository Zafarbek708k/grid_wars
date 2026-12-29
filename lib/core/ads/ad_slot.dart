import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// One unused SDK ad. A prefetch and a simultaneous UI request share the
/// same future. Only take() transfers ownership to a screen/presentation.
class AdSlot<T extends Ad> {
  AdSlot({this.lifetime = const Duration(minutes: 55), DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Duration lifetime;
  Future<void>? _pending;
  Timer? _expiry;
  T? _ad;
  DateTime? _loadedAt;
  DateTime? _retryAfter;
  int _generation = 0;

  bool get ready {
    final loadedAt = _loadedAt;
    if (loadedAt == null) return false;
    final age = _clock().difference(loadedAt);
    if (age.isNegative || age >= lifetime) clear();
    return _ad != null;
  }

  Future<void> fill(Future<T?> Function() load, {bool retry = false}) {
    if (ready) return Future.value();
    final pending = _pending;
    if (pending != null) return pending;
    if (!retry && _retryAfter != null && _clock().isBefore(_retryAfter!)) return Future.value();
    final generation = _generation;
    return _pending = _fill(load, generation).whenComplete(() {
      if (generation == _generation) _pending = null;
    });
  }

  Future<void> _fill(Future<T?> Function() load, int generation) async {
    final ad = await load();
    if (generation != _generation) {
      if (ad != null) disposeAd(ad);
      return;
    }
    if (ad == null) {
      _retryAfter = _clock().add(const Duration(seconds: 25));
      return;
    }
    _ad = ad;
    _retryAfter = null;
    _loadedAt = _clock();
    _expiry = Timer(lifetime, clear);
  }

  T? take() {
    if (!ready) return null;
    final ad = _ad;
    _ad = null;
    _loadedAt = null;
    _expiry?.cancel();
    _expiry = null;
    return ad;
  }

  void clear() {
    _generation++;
    _pending = null;
    _retryAfter = null;
    _expiry?.cancel();
    _expiry = null;
    final ad = _ad;
    _ad = null;
    _loadedAt = null;
    if (ad != null) disposeAd(ad);
  }
}

void disposeAd(Ad ad) => unawaited(ad.dispose().catchError((Object _) {}));
