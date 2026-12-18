import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';
import 'package:grid_wars/core/widgets/game_artwork.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/blocs/daily_challenge_cubit.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_tags.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_visuals.dart';

class DailyChallengeHero extends StatelessWidget {
  const DailyChallengeHero({super.key, required this.state, required this.onPlay});

  final DailyChallengeState state;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final completed = state.isCompletedToday;
    final color = completed ? const Color(0xFF8AE0B7) : const Color(0xFFFFC776);
    return ArcadeSurface(
      accent: color,
      radius: 30,
      depth: 7,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DailyChallengeTag(completed: completed),
                ),
              ),
              const SizedBox(width: 12),
              const ExcludeSemantics(
                child: ArcadeBadge(icon: Icons.emoji_events_rounded, color: Color(0xFFFFC776), size: 36),
              ),
            ],
          ),
          ExcludeSemantics(
            child: SizedBox(
              height: 210,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 210,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0)]),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    child: Container(
                      width: 160,
                      height: 29,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF3B5368), Color(0xFF17253B)],
                        ),
                        border: Border.all(color: Colors.white24),
                        boxShadow: const [BoxShadow(color: Color(0xFF0C1422), offset: Offset(0, 6))],
                      ),
                    ),
                  ),
                  Positioned(bottom: 24, child: GameArtwork(game: state.game.app, size: 185)),
                ],
              ),
            ),
          ),
          Text(
            state.game.title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            state.game.localizedGoal,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFB7C9DC), fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 22),
          ArcadePressable(
            radius: 18,
            onTap: onPlay,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(color, Colors.white, 0.3)!, color, Color.lerp(color, Colors.black, 0.15)!],
                ),
                border: Border.all(color: Colors.white54),
                boxShadow: [
                  BoxShadow(color: Color.lerp(color, const Color(0xFF122238), 0.6)!, offset: const Offset(0, 5)),
                  const BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 10)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(completed ? Icons.replay_rounded : Icons.play_arrow_rounded, color: const Color(0xFF243047)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      (completed ? LocaleKeys.playAgain : LocaleKeys.dailyStart).tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF243047), fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (completed) ...[
            const SizedBox(height: 16),
            Text(
              LocaleKeys.dailyComeBack.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF8AE0B7), fontSize: 12),
            ),
          ],
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
