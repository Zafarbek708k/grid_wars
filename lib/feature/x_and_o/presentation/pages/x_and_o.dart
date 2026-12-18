import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import '../blocs/x_and_o_bloc/x_o_bloc.dart';
import '../widgets/xo_board.dart';
import '../widgets/xo_options.dart';
import '../widgets/xo_style.dart';

class XAndO extends StatelessWidget {
  const XAndO({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF282036),
    body: XOBackground(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: ClayBackButton(onTap: () => Navigator.of(context).pop(), color: const Color(0xFF8A6CB3)),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'xoUi.title'.tr(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: xoCream, fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<XOBloc, XOState>(
                builder: (context, state) => LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680 && constraints.maxWidth > constraints.maxHeight;
                    final width = math.min(constraints.maxWidth - 32, wide ? 940.0 : 440.0);
                    final board = XOBoard(
                      state: state,
                      onTap: (index) => context.read<XOBloc>().add(TabEvent(index: index)),
                    );
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: width),
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _details(context, state),
                                          const SizedBox(height: 20),
                                          _actions(context, state),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 28),
                                    SizedBox(
                                      width: math.min(width * .5, math.max(210, constraints.maxHeight - 40)),
                                      child: board,
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _details(context, state),
                                    const SizedBox(height: 22),
                                    board,
                                    const SizedBox(height: 22),
                                    _actions(context, state),
                                  ],
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _details(BuildContext context, XOState state) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Image.asset(
            'assets/images/game_cards/ticTacToe.webp',
            width: 82,
            height: 82,
            cacheWidth: 256,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'xoUi.tagline'.tr(),
                  style: const TextStyle(color: xoCream, fontSize: 19, fontWeight: FontWeight.w900, height: 1.25),
                ),
                const SizedBox(height: 6),
                Text('xoUi.subtitle'.tr(), style: const TextStyle(color: Color(0xFFC3B4D4), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      XOOptions(
        state: state,
        onMode: (mode) => context.read<XOBloc>().add(SelectMode$XOEvent(mode: mode)),
        onDifficulty: (difficulty) => context.read<XOBloc>().add(SelectDifficulty$XOEvent(difficulty: difficulty)),
      ),
      const SizedBox(height: 18),
      XOStatus(state: state),
    ],
  );

  Widget _actions(BuildContext context, XOState state) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        (state.isGameOver ? 'xoUi.rematch' : 'xoUi.hint').tr(),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFFC3B4D4), fontSize: 12, height: 1.5),
      ),
      const SizedBox(height: 16),
      XOAction(
        label: (state.isGameOver ? LocaleKeys.playAgain : LocaleKeys.resetGame).tr(),
        icon: state.isGameOver ? Icons.replay_rounded : Icons.refresh_rounded,
        onTap: () => context.read<XOBloc>().add(const ResetGameEvent()),
      ),
      if (state.isGameOver) ...[
        const SizedBox(height: 15),
        XOAction(
          label: LocaleKeys.backToHome.tr(),
          icon: Icons.home_rounded,
          primary: false,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    ],
  );
}
