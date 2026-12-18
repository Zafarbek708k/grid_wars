import 'package:flutter/material.dart';

import 'package:grid_wars/core/widgets/buttons/clay_button.dart';

class PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const PauseOverlay({super.key, required this.onResume, required this.onRestart, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return _BaseModal(
      title: 'GAME PAUSED',
      icon: Icons.pause_circle_outline,
      accentColor: Colors.cyanAccent,
      actions: [
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'RESUME',
          icon: Icons.play_arrow_rounded,
          color: Colors.cyanAccent,
          onTap: onResume,
        ),
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'RESTART',
          icon: Icons.replay_rounded,
          color: Colors.amberAccent,
          onTap: onRestart,
        ),
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'QUIT',
          icon: Icons.exit_to_app_rounded,
          color: Colors.redAccent,
          onTap: onExit,
        ),
      ],
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const GameOverOverlay({super.key, required this.score, required this.onRestart, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return _BaseModal(
      title: 'GAME OVER',
      subtitle: 'FINAL SCORE: $score',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      accentColor: Colors.redAccent,
      actions: [
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'TRY AGAIN',
          icon: Icons.replay_rounded,
          color: Colors.greenAccent,
          onTap: onRestart,
        ),
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'EXIT TO MENU',
          icon: Icons.home_rounded,
          color: Colors.blueGrey,
          onTap: onExit,
        ),
      ],
    );
  }
}

class LevelCompleteOverlay extends StatelessWidget {
  final int score;
  final int timeRemaining;
  final bool isLastLevel;
  final VoidCallback onNextLevel;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const LevelCompleteOverlay({
    super.key,
    required this.score,
    required this.timeRemaining,
    this.isLastLevel = false,
    required this.onNextLevel,
    required this.onRestart,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseModal(
      title: isLastLevel ? 'ALL LEVELS CLEAR!' : 'LEVEL CLEAR!',
      subtitle: 'SCORE: $score  •  TIME BONUS: +${timeRemaining * 10}',
      icon: Icons.emoji_events_rounded,
      accentColor: Colors.amberAccent,
      actions: [
        if (!isLastLevel)
          ClayButton(
            compact: true,
            expand: true,
            wrapLabel: true,
            label: 'NEXT LEVEL',
            icon: Icons.arrow_forward_rounded,
            color: Colors.amberAccent,
            onTap: onNextLevel,
          ),
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'REPLAY',
          icon: Icons.replay_rounded,
          color: Colors.cyanAccent,
          onTap: onRestart,
        ),
        ClayButton(
          compact: true,
          expand: true,
          wrapLabel: true,
          label: 'EXIT',
          icon: Icons.home_rounded,
          color: Colors.blueGrey,
          onTap: onExit,
        ),
      ],
    );
  }
}

class _BaseModal extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final List<Widget> actions;

  const _BaseModal({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black87,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1E2E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentColor, width: 2),
                  boxShadow: [BoxShadow(color: accentColor.withValues(alpha: .25), blurRadius: 20)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 48, color: accentColor),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: accentColor, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ],
                    const SizedBox(height: 20),
                    for (var index = 0; index < actions.length; index++) ...[
                      if (index > 0) const SizedBox(height: 12),
                      actions[index],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
