import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'math_text.dart';

class MentalResultDialog extends StatelessWidget {
  const MentalResultDialog({
    super.key,
    required this.onRestart,
    required this.score,
    required this.userAnswerText,
    required this.correctAnswerText,
    required this.userAnswerHighlightText,
    required this.correctAnswerHighlightText,
  });
  final String userAnswerText;
  final String userAnswerHighlightText;
  final String correctAnswerText;
  final String correctAnswerHighlightText;
  final int score;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => GameResultDialog(
    game: HomeScreenApps.math,
    title: LocaleKeys.result.tr(),
    onReplay: onRestart,
    details: [
      GameStat(game: HomeScreenApps.math, label: LocaleKeys.score.tr(), value: '$score'),
      const SizedBox(height: 18),
      _answer(LocaleKeys.yourAnswer.tr(), userAnswerText, userAnswerHighlightText, const Color(0xFFFF9D95)),
      const SizedBox(height: 14),
      _answer(LocaleKeys.correctAnswer.tr(), correctAnswerText, correctAnswerHighlightText, const Color(0xFFA1E8AE)),
    ],
  );

  Widget _answer(String title, String text, String highlight, Color color) => Column(
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: MathText(question: text, highlight: highlight, color: color),
      ),
    ],
  );
}
