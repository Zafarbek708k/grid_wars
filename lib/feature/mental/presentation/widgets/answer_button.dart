import 'package:flutter/material.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';

class AnswerButton extends StatelessWidget {
  const AnswerButton({super.key, required this.onTap, required this.answerText, required this.isGameOver, this.color});
  final VoidCallback onTap;
  final String answerText;
  final Color? color;
  final bool isGameOver;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(HomeScreenApps.math);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Semantics(
          button: true,
          enabled: !isGameOver,
          label: answerText,
          child: Container(
            decoration: color == null
                ? palette.surface(radius: 16)
                : palette.tile(color: color, borderRadius: BorderRadius.circular(16)),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: isGameOver ? null : onTap,
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 62,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          answerText,
                          style: TextStyle(color: palette.paper, fontWeight: FontWeight.w900, fontSize: 24),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
