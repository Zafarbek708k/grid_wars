import 'dart:math' as math;
import '../../ads/game_banner_ad.dart';
export 'game_tools.dart';
import 'package:flutter/material.dart';
import '../../enums/home_screen_apps.dart';
import '../buttons/clay_button.dart';
import 'game_palette.dart';
export 'game_palette.dart';
export 'game_controls.dart';
export 'game_result_dialog.dart';

class GameScene extends StatelessWidget {
  const GameScene({
    super.key,
    required this.game,
    required this.body,
    this.footer,
    this.actions = const [],
    this.minBodyHeight = 620,
    this.naturalBody = false,
  });
  final HomeScreenApps game;
  final Widget body;
  final Widget? footer;
  final List<Widget> actions;
  final double minBodyHeight;
  final bool naturalBody;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    return Scaffold(
      backgroundColor: palette.base,
      body: GameBackdrop(
        game: game,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 50,
                child: Row(
                  children: [
                    SizedBox(
                      width: 50,
                      child: ClayBackButton(
                        color: Color.lerp(palette.accent, palette.base, .35)!,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          game.name,
                          style: TextStyle(color: palette.paper, fontSize: 20, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
              Expanded(
                child: GameViewport(
                  includeBanner: game != HomeScreenApps.sudoku,
                  minBodyHeight: minBodyHeight,
                  naturalBody: naturalBody,
                  footer: footer,
                  body: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keep the play field fixed. Only scale the game, never the native ad view.
/// Small windows keep the entire available area for the game.
class GameViewport extends StatelessWidget {
  const GameViewport({
    super.key,
    required this.body,
    this.includeBanner = true,
    this.minBodyHeight = 440,
    this.naturalBody = false,
    this.footer,
  });
  final Widget body;
  final Widget? footer;
  final bool includeBanner;
  final double minBodyHeight;
  final bool naturalBody;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.25,
    child: LayoutBuilder(
      builder: (context, available) {
        final footerHeight = footer == null ? 0 : 80;
        final showBanner = includeBanner && available.maxHeight >= math.max(605, minBodyHeight + footerHeight + 108);
        return Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = box.maxWidth.clamp(320.0, 480.0);
                  return Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: width,
                        height: naturalBody ? null : math.max(minBodyHeight + footerHeight, box.maxHeight),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (naturalBody) body else Expanded(child: body),
                            if (footer != null)
                              Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: footer!),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (showBanner) const GameBannerAd(),
          ],
        );
      },
    ),
  );
}

class GameBackdrop extends StatelessWidget {
  const GameBackdrop({super.key, required this.game, required this.child});
  final HomeScreenApps game;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(palette.base, palette.accent, .12)!,
            palette.base,
            Color.lerp(palette.base, Colors.black, .35)!,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(child: CustomPaint(painter: _Scenery(palette))),
            ),
          ),
          Positioned(
            right: -70,
            bottom: -25,
            child: IgnorePointer(
              child: Image.asset(
                game.artwork,
                width: 380,
                height: 380,
                cacheWidth: 570,
                opacity: const AlwaysStoppedAnimation(.065),
                excludeFromSemantics: true,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Scenery extends CustomPainter {
  const _Scenery(this.palette);
  final GamePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [palette.accent.withValues(alpha: .15), palette.base.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .15, 100), radius: size.width * .8));
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;
    for (var i = 0; i < 12; i++) {
      canvas.save();
      canvas.translate((i * 139.0 + 30) % size.width, (i * 181.0 + 65) % size.height);
      canvas.rotate(i.isEven ? .2 : -.2);
      paint.color = palette.accent.withValues(alpha: .055);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 32, 32), const Radius.circular(9)), paint);
      paint.color = palette.paper.withValues(alpha: .11);
      canvas.drawCircle(const Offset(4, 4), 1.5, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _Scenery oldDelegate) => oldDelegate.palette.accent != palette.accent;
}
