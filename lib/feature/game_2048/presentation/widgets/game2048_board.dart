import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../blocs/game2048_bloc/game2048_bloc.dart';
import 'game2048_style.dart';

class Game2048Board extends StatelessWidget {
  const Game2048Board({super.key, required this.board, required this.onMove});
  final List<List<int>> board;
  final ValueChanged<SwipeDirection> onMove;

  void _swipe(double? velocity, SwipeDirection positive, SwipeDirection negative) {
    if (velocity == null || velocity.abs() < 100) return;
    onMove(velocity > 0 ? positive : negative);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'game2048Ui.board'.tr(),
    hint: 'game2048Ui.hint'.tr(),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (d) => _swipe(d.primaryVelocity, SwipeDirection.down, SwipeDirection.up),
      onHorizontalDragEnd: (d) => _swipe(d.primaryVelocity, SwipeDirection.right, SwipeDirection.left),
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: game2048Surface(radius: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final gap = constraints.maxWidth < 260 ? 6.0 : 9.0;
                // Rows avoid GridView's automatic safe-area padding and scrolling.
                return Column(
                  children: [
                    for (var row = 0; row < 4; row++) ...[
                      if (row > 0) SizedBox(height: gap),
                      Expanded(
                        child: Row(
                          children: [
                            for (var col = 0; col < 4; col++) ...[
                              if (col > 0) SizedBox(width: gap),
                              Expanded(child: Game2048Tile(value: board[row][col])),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class Game2048Tile extends StatelessWidget {
  const Game2048Tile({super.key, required this.value});
  final int value;

  static const _colors = {
    2: Color(0xFFFFEBC7),
    4: Color(0xFFFFD996),
    8: Color(0xFFFFB970),
    16: Color(0xFFFFA060),
    32: Color(0xFFF58164),
    64: Color(0xFFEA6453),
    128: Color(0xFFEFC16B),
    256: Color(0xFFEAB34B),
    512: Color(0xFFE7A535),
    1024: Color(0xFFFFCB4B),
    2048: Color(0xFFFFDA67),
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[value] ?? const Color(0xFFAB87D1);
    final empty = value == 0;
    final textColor = value <= 16 || value >= 128 && value <= 2048 ? game2048Ink : Colors.white;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160);
    return Semantics(
      label: empty ? 'game2048Ui.empty'.tr() : '$value',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: AnimatedContainer(
          duration: duration,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: empty
                  ? const [Color(0xFF2B2223), Color(0xFF3C2E2B)]
                  : [Color.lerp(color, Colors.white, .3)!, color, Color.lerp(color, const Color(0xFF9D541F), .15)!],
            ),
            border: Border.all(color: empty ? const Color(0xFF574138) : Colors.white.withValues(alpha: .5)),
            boxShadow: empty
                ? null
                : [
                    BoxShadow(color: Color.lerp(color, const Color(0xFF4C2414), .65)!, offset: const Offset(0, 4)),
                    const BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 5)),
                    if (value >= 2048) BoxShadow(color: game2048Gold.withValues(alpha: .3), blurRadius: 12),
                  ],
          ),
          child: empty
              ? null
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: 3,
                      left: 6,
                      right: 6,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: AnimatedSwitcher(
                          duration: duration,
                          transitionBuilder: (child, animation) => ScaleTransition(
                            scale: Tween<double>(begin: .8, end: 1).animate(animation),
                            child: FadeTransition(opacity: animation, child: child),
                          ),
                          child: FittedBox(
                            key: ValueKey(value),
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$value',
                              style: TextStyle(
                                fontSize: 32,
                                height: 1,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                                shadows: const [Shadow(color: Colors.white24, offset: Offset(0, 1))],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
