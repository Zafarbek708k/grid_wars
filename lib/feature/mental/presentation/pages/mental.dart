import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import '../../domain/entities/answer.dart';
import '../blocs/mental_bloc/mental_bloc.dart';
import '../widgets/answers_grid.dart';
import '../widgets/time_progress_bar.dart';
import '../widgets/mental_result_dialog.dart';

class Mental extends StatelessWidget {
  const Mental({super.key});

  void _result(BuildContext context, MentalState state) {
    final bloc = context.read<MentalBloc>();
    final question = state.questions[state.currentQuestionIndex];
    final selected = question.answers.firstWhere((a) => a.isSelected, orElse: () => Answer(answerText: '_')).answerText;
    final correct = question.answers.firstWhere((a) => a.isCorrect).answerText;
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (dialogContext) => MentalResultDialog(
        score: state.correctAnswerCount,
        userAnswerText: question.questionText.replaceAll('?', selected),
        userAnswerHighlightText: selected,
        correctAnswerText: question.questionText.replaceAll('?', correct),
        correctAnswerHighlightText: correct,
        onRestart: () {
          Navigator.of(dialogContext).pop();
          if (!bloc.isClosed) bloc.add(const RestartGame$MentalEvent());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(HomeScreenApps.math);
    final session = context.read<MentalBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.math,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          small: 5,
          large: 15,
          onOpen: () => session.panelOpen = true,
          onClose: () => session.panelOpen = false,
          soundEvents: session.stream.map((s) => s.currentQuestionIndex).distinct(),
        ),
      ],
      game: HomeScreenApps.math,
      minBodyHeight: 415,
      footer: GameAction(
        game: HomeScreenApps.math,
        label: LocaleKeys.resetGame.tr(),
        onTap: () {
          if (!session.state.isGameOver) session.add(const RestartGame$MentalEvent());
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: BlocConsumer<MentalBloc, MentalState>(
          listenWhen: (p, c) => !p.isResult && c.isResult,
          listener: _result,
          builder: (context, state) {
            if (state.questions.isEmpty) return Center(child: CircularProgressIndicator(color: palette.accent));
            final question = state.questions[state.currentQuestionIndex];
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GameStat(game: HomeScreenApps.math, label: LocaleKeys.time.tr(), value: '${state.timer}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GameStat(
                        game: HomeScreenApps.math,
                        label: LocaleKeys.score.tr(),
                        value: '${state.correctAnswerCount}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TimerProgressBar(
                  key: ValueKey(state.currentQuestionIndex),
                  remaining: state.timer,
                  duration: state.timeBudget,
                  color: palette.accent,
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: palette.surface(light: true, radius: 24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          question.questionText,
                          style: TextStyle(color: palette.base, fontSize: 34, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AnswersGrid(
                  answers: question.answers,
                  isGameOver: state.isGameOver,
                  onTap: (index) => context.read<MentalBloc>().add(SelectAnswer$MentalEvent(answerIndex: index)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
