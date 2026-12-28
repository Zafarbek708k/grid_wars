import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import '../blocs/game2048_bloc/game2048_bloc.dart';
import '../widgets/game2048_board.dart';
import '../widgets/game2048_result_dialog.dart';
import '../widgets/game2048_style.dart';

class Game2048 extends StatelessWidget {
  const Game2048({super.key});

  void _result(BuildContext context, Game2048State state) {
    final bloc = context.read<Game2048Bloc>();
    final pageNavigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (dialogContext) => Game2048ResultDialog(
        won: state.hasWon && !state.isGameOver,
        score: state.score,
        best: state.best,
        onReplay: () {
          Navigator.of(dialogContext).pop();
          if (!bloc.isClosed) bloc.add(const NewGame$Game2048Event());
        },
        onHome: () {
          Navigator.of(dialogContext).pop();
          pageNavigator.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<Game2048Bloc>();
    return Scaffold(
      backgroundColor: const Color(0xFF241D27),
      body: Game2048Background(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: ClayBackButton(onTap: () => Navigator.of(context).pop(), color: const Color(0xFFB67B42)),
                    ),
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '2048',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFFE8BB),
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                    GameTools(
                      game: HomeScreenApps.game2048,
                      session: session,
                      limit: () => session.bonusLimit,
                      grant: session.grantBonus,
                      options: () => _hint(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocConsumer<Game2048Bloc, Game2048State>(
                  listenWhen: (previous, current) =>
                      (!previous.hasWon && current.hasWon) || (!previous.isGameOver && current.isGameOver),
                  listener: _result,
                  builder: (context, state) {
                    if (state.board.isEmpty) return const SizedBox.shrink();
                    final board = Game2048Board(
                      board: state.board,
                      onMove: (direction) => context.read<Game2048Bloc>().add(Move$Game2048Event(direction: direction)),
                    );
                    return GameViewport(
                      minBodyHeight: 380,
                      footer: _reset(context),
                      body: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Column(
                          children: [
                            _details(context, state),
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

  Widget _details(BuildContext context, Game2048State state) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Game2048Stat(label: LocaleKeys.score.tr(), value: state.score),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Game2048Stat(label: 'game2048Ui.best'.tr(), value: state.best, best: true),
          ),
        ],
      ),
    ],
  );

  Widget _hint() => Text(
    'game2048Ui.hint'.tr(),
    textAlign: TextAlign.center,
    style: const TextStyle(color: Color(0xFFC9AF96), fontSize: 12, height: 1.5),
  );

  Widget _reset(BuildContext context) => Game2048Action(
    label: LocaleKeys.resetGame.tr(),
    icon: Icons.refresh_rounded,
    onTap: () => context.read<Game2048Bloc>().add(const NewGame$Game2048Event()),
  );
}
