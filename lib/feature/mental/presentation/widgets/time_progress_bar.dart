import 'package:flutter/material.dart';

/// Animate only between timer events. A separate countdown would continue
/// behind the ad and lose synchronization when bonus seconds are awarded.
class TimerProgressBar extends StatelessWidget {
  const TimerProgressBar({super.key, required this.remaining, required this.duration, required this.color});

  final int remaining, duration;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: (remaining / duration).clamp(0.0, 1.0)),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 240),
    builder: (_, value, _) =>
        LinearProgressIndicator(value: value, color: color, minHeight: 8, borderRadius: BorderRadius.circular(5)),
  );
}
