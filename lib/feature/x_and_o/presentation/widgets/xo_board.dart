import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../blocs/x_and_o_bloc/x_o_bloc.dart';
import 'xo_mark.dart';
import 'xo_style.dart';

class XOBoard extends StatelessWidget {
  const XOBoard({super.key, required this.state, required this.onTap});
  final XOState state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: xoSurface(light: true, radius: 28),
        child: Column(
          children: [
            for (var row = 0; row < 3; row++) ...[
              if (row > 0) const SizedBox(height: 10),
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < 3; col++) ...[
                      if (col > 0) const SizedBox(width: 10),
                      Expanded(child: _cell(context, row * 3 + col)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _cell(BuildContext context, int index) {
    final item = state.board[index];
    final winning = state.winningLine.contains(index);
    final enabled = item.isEmpty && !state.isGameOver && !state.isBotTurn;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 230);
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'xoUi.cell'.tr(
        namedArgs: {
          'row': '${index ~/ 3 + 1}',
          'col': '${index % 3 + 1}',
          'mark': item.isEmpty ? 'xoUi.empty'.tr() : item.name,
        },
      ),
      child: AnimatedContainer(
        duration: duration,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: winning
                ? const [Color(0xFFE4FBD6), Color(0xFFB8DFAD)]
                : const [Color(0xFFFFF9EC), Color(0xFFF4E4CD), Color(0xFFE8CCAA)],
          ),
          border: Border.all(color: winning ? const Color(0xFF78B36C) : const Color(0xFFFFFCF2), width: 1.5),
          boxShadow: [
            BoxShadow(color: winning ? const Color(0xFF6F9560) : const Color(0xFFB59782), offset: const Offset(0, 4)),
            const BoxShadow(color: Color(0x22714A39), blurRadius: 5, offset: Offset(0, 5)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? () => onTap(index) : null,
            excludeFromSemantics: true,
            borderRadius: BorderRadius.circular(17),
            splashColor: xoLavender.withValues(alpha: .2),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: SizedBox.expand(
                  key: ValueKey(item),
                  child: XOMark(item: item),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
