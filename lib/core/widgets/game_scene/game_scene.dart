import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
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
    this.showIntroduction = true,
  });
  final HomeScreenApps game;
  final Widget body;
  final Widget? footer;
  final List<Widget> actions;
  final double minBodyHeight;
  final bool naturalBody;
  final bool showIntroduction;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    final artworkKey = game.artwork.split('/').last.split('.').first;
    final textScale = math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);
    final footerInline =
        MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical < 480 || textScale > 1.5;
    return Scaffold(
      backgroundColor: palette.base,
      body: GameBackdrop(
        game: game,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => Column(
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
                      if (actions.isEmpty) const SizedBox(width: 50) else ...actions,
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = math.min(constraints.maxWidth, 580.0);
                      return SingleChildScrollView(
                        child: Center(
                          child: SizedBox(
                            width: width,
                            child: Column(
                              children: [
                                if (showIntroduction) Padding(
                                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        game.artwork,
                                        width: 64,
                                        height: 64,
                                        cacheWidth: 192,
                                        excludeFromSemantics: true,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'gameScenes.$artworkKey'.tr(),
                                          style: TextStyle(
                                            color: palette.paper,
                                            fontSize: 13,
                                            height: 1.4,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (naturalBody)
                                  body
                                else
                                  SizedBox(
                                    height: math.max(minBodyHeight * textScale, constraints.maxHeight - (showIntroduction ? 84 : 0)),
                                    child: body,
                                  ),
                                if (footer != null && footerInline)
                                  Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), child: footer!),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // A long translated button must remain reachable even in a short
                // landscape window or when accessibility text is enlarged.
                if (footer != null && !footerInline)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: viewport.maxHeight * .28),
                    child: SingleChildScrollView(
                      primary: false,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Center(
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540), child: footer!),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
