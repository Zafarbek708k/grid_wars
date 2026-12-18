import 'package:flutter/material.dart';
import '../enums/home_screen_apps.dart';

/// Original game artwork, shared by active and coming-soon cards.
/// Decode at the display density rather than retaining large source images.
class GameArtwork extends StatelessWidget {
  const GameArtwork({super.key, required this.game, this.size = 88, this.dimmed = false});
  final HomeScreenApps game;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil().clamp(96, 320);
    return RepaintBoundary(
      child: Image.asset(
        game.artwork,
        width: size,
        height: size,
        cacheWidth: pixels,
        cacheHeight: pixels,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        opacity: AlwaysStoppedAnimation(dimmed ? 0.55 : 1.0),
      ),
    );
  }
}
