import 'dart:math' as math;

import 'package:flutter/material.dart';

class SplashHero extends StatelessWidget {
  const SplashHero({super.key, required this.progress, this.size = 352});

  static const asset = 'assets/images/splash_arena.webp';

  final Animation<double> progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final decodeSize = (size * MediaQuery.devicePixelRatioOf(context)).ceil().clamp(256, 960);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: progress,
        child: RepaintBoundary(
          child: Image.asset(
            asset,
            width: size,
            height: size,
            cacheWidth: decodeSize,
            cacheHeight: decodeSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
        builder: (context, child) {
          final arrival = const Interval(0, 0.46, curve: Curves.easeOutBack).transform(progress.value);
          final fade = const Interval(0, 0.18, curve: Curves.easeOut).transform(progress.value);
          final float = math.sin(progress.value * math.pi * 2) * 4;
          return Opacity(
            opacity: fade,
            child: Transform.translate(
              offset: Offset(0, (1 - arrival) * 32 + float),
              child: Transform.scale(scale: 0.82 + arrival * 0.18, child: child),
            ),
          );
        },
      ),
    );
  }
}
