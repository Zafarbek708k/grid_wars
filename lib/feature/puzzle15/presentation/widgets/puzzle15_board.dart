import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../blocs/puzzle15_bloc/puzzle15_bloc.dart';
import 'puzzle15_style.dart';

class Puzzle15Board extends StatelessWidget {
  const Puzzle15Board({super.key, required this.state, required this.onTap});
  final Puzzle15State state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160);
    final blank = state.tiles.indexOf(0);
    return AspectRatio(
      aspectRatio: 1,
      child: RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: puzzleSurface(wood: true, radius: 26),
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFF69472F), borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final gap = state.size == 6 ? 5.0 : 7.0;
                  final side = (constraints.maxWidth - gap * (state.size - 1)) / state.size;
                  return Stack(
                    children: [
                      for (var i = 0; i < state.tiles.length; i++)
                        Positioned(
                          left: (i % state.size) * (side + gap),
                          top: (i ~/ state.size) * (side + gap),
                          width: side,
                          height: side,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFF553A2C),
                              borderRadius: BorderRadius.circular(side * .18),
                            ),
                          ),
                        ),
                      // Keys follow numbers rather than cells, so the same tile
                      // slides into the empty slot instead of being recreated.
                      for (var i = 0; i < state.tiles.length; i++)
                        if (state.tiles[i] != 0)
                          AnimatedPositioned(
                            key: ValueKey(state.tiles[i]),
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            left: (i % state.size) * (side + gap),
                            top: (i ~/ state.size) * (side + gap),
                            width: side,
                            height: side,
                            child: _Tile(
                              value: state.tiles[i],
                              correct: state.tiles[i] == i + 1,
                              enabled:
                                  !state.isSolved &&
                                  ((i ~/ state.size - blank ~/ state.size).abs() +
                                          (i % state.size - blank % state.size).abs() ==
                                      1),
                              side: side,
                              onTap: () => onTap(i),
                            ),
                          ),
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
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.correct,
    required this.enabled,
    required this.side,
    required this.onTap,
  });
  final int value;
  final bool correct;
  final bool enabled;
  final double side;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final teal = value.isOdd;
    final radius = BorderRadius.circular(side * .18);
    return Semantics(
      label: 'puzzle15Ui.tile'.tr(namedArgs: {'n': '$value'}),
      hint: enabled ? 'puzzle15Ui.movable'.tr() : null,
      button: true,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: teal
                  ? const [Color(0xFF94EBDB), Color(0xFF3BB7A6), Color(0xFF219185)]
                  : const [Color(0xFFFFF3D5), Color(0xFFF3D69F), Color(0xFFE7BB7D)],
            ),
            border: Border.all(
              color: correct ? const Color(0xFFECFFB9) : (teal ? const Color(0xFFABF5DF) : const Color(0xFFFFF6DB)),
              width: correct ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(color: teal ? const Color(0xFF136D60) : const Color(0xFFAA783F), offset: const Offset(0, 4)),
              const BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 5)),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? onTap : null,
              excludeFromSemantics: true,
              borderRadius: radius,
              child: Stack(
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
                      padding: const EdgeInsets.all(5),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$value',
                          style: TextStyle(
                            fontSize: 29,
                            height: 1,
                            color: teal ? const Color(0xFFFFF7DC) : puzzleInk,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: teal ? const Color(0xFF258978) : Colors.white60,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (enabled)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: teal ? Colors.white70 : puzzleInk.withValues(alpha: .5),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
