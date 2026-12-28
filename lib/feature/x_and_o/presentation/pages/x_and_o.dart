import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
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
  Widget build(BuildContext context) {
    final session = context.read<XOBloc>();
    return Scaffold(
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
                    GameTools(
                      game: HomeScreenApps.ticTacToe,
                      session: session,
                      limit: () => session.bonusLimit,
                      grant: session.grantBonus,
                      large: 2,
                      options: () => BlocBuilder<XOBloc, XOState>(
                        bloc: session,
                        builder: (_, state) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            XOOptions(
                              state: state,
                              onMode: (mode) => context.read<XOBloc>().add(SelectMode$XOEvent(mode: mode)),
                              onDifficulty: (difficulty) =>
                                  context.read<XOBloc>().add(SelectDifficulty$XOEvent(difficulty: difficulty)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<XOBloc, XOState>(
                  builder: (context, state) {
                    final board = XOBoard(
                      state: state,
                      onTap: (index) => context.read<XOBloc>().add(TabEvent(index: index)),
                    );
                    return GameViewport(
                      minBodyHeight: 380,
                      footer: _actions(context, state),
                      body: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Column(
                          children: [
                            XOStatus(state: state),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Center(child: AspectRatio(aspectRatio: 1, child: board)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, XOState state) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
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
