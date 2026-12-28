import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/hangman/domain/services/hangman_engine.dart';
import 'package:grid_wars/feature/hangman/presentation/blocs/hangman_bloc/hangman_bloc.dart';
import 'package:grid_wars/feature/hangman/presentation/widgets/hangman_figure_painter.dart';

class Hangman extends StatelessWidget {
  const Hangman({super.key});

  @override
  Widget build(BuildContext context) {
    final Color accent = gameAccentColor(HomeScreenApps.hangman);

    final session = context.read<HangmanBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.hangman,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          large: 2,
        ),
      ],
      naturalBody: true,
      game: HomeScreenApps.hangman,
      minBodyHeight: 470,
      body: BlocConsumer<HangmanBloc, HangmanState>(
        listenWhen: (previous, current) => !previous.isGameOver && current.isGameOver,
        listener: (context, state) {
          final bloc = context.read<HangmanBloc>();
          showDialog(
            context: context,
            useRootNavigator: false,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: _ResultDialog(won: state.isWin, word: state.word),
            ),
          );
        },
        builder: (context, state) {
          if (state.word.isEmpty) return const SizedBox.shrink();

          return Column(
            children: [
              const SizedBox(height: 8),
              _HintChip(hint: state.hint),
              const SizedBox(height: 12),
              SizedBox(
                height: 150,
                width: 150,
                child: CustomPaint(
                  painter: HangmanFigurePainter(wrongGuessCount: state.wrongGuessCount, color: accent),
                ),
              ),
              Text(
                'gameUi.guesses'.tr(namedArgs: {'n': '${HangmanEngine.maxWrongGuesses - state.wrongGuessCount}'}),
                style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 8,
                  children: state.maskedWord.split('').map((c) => _LetterTile(letter: c)).toList(),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: _Keyboard(state: state, accent: accent),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.hangman,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<HangmanBloc>().add(const NewGame$HangmanEvent()),
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  const _HintChip({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: GamePalette.forGame(HomeScreenApps.hangman).tile(
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        hint.toUpperCase(),
        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final bool revealed = letter != '_';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 28,
      height: 36,
      alignment: Alignment.center,
      decoration: GamePalette.forGame(HomeScreenApps.hangman).tile(
        color: revealed ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        border: const Border(bottom: BorderSide(color: Colors.white54, width: 2)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          revealed ? letter : '',
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}

class _Keyboard extends StatelessWidget {
  const _Keyboard({required this.state, required this.accent});

  final HangmanState state;
  final Color accent;

  static const String _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: _letters.split('').map((letter) {
        final bool guessed = state.guessedLetters.contains(letter);
        final bool correct = guessed && state.word.contains(letter);
        final Color fill = !guessed
            ? Colors.white.withValues(alpha: 0.08)
            : correct
            ? const Color(0xFF2E7D32)
            : const Color(0xFFB71C1C);

        return SizedBox(
          width: 32,
          height: 40,
          child: Container(
            decoration: GamePalette.forGame(
              HomeScreenApps.hangman,
            ).tile(color: fill, borderRadius: BorderRadius.circular(8)),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: (guessed || state.isGameOver)
                    ? null
                    : () => context.read<HangmanBloc>().add(GuessLetter$HangmanEvent(letter: letter)),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Text(
                        letter,
                        style: TextStyle(
                          color: guessed ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.won, required this.word});

  final bool won;
  final String word;

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.hangman,
      title: (won ? LocaleKeys.youWin : LocaleKeys.gameOver).tr(),
      details: [
        Text(
          word,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900),
        ),
      ],
      onReplay: () {
        Navigator.of(context).pop();
        context.read<HangmanBloc>().add(const NewGame$HangmanEvent());
      },
    );
  }
}
