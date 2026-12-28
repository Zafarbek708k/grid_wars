import 'package:flutter/foundation.dart';

/// Advances only during gameplay. A frame that crosses the expiry time
/// receives the slowdown for just its remaining boosted fraction.
class HalfSpeed extends ValueNotifier<int> {
  HalfSpeed() : super(0);
  double _remaining = 0;
  void start(int seconds) {
    _remaining = seconds.toDouble();
    value = seconds;
  }

  double advance(double dt) {
    if (_remaining == 0) return dt;
    final slowed = dt.clamp(0.0, _remaining);
    _remaining -= slowed;
    value = _remaining.ceil();
    return dt - slowed * .5;
  }
}
