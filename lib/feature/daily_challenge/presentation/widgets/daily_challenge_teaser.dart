import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';
import 'package:grid_wars/core/widgets/game_artwork.dart';
import 'package:grid_wars/feature/daily_challenge/domain/services/daily_challenge_service.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_tags.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_visuals.dart';

class DailyChallengeTeaser extends StatelessWidget {
  const DailyChallengeTeaser({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final game = DailyChallengeService.todayGame;
    final completed = DailyChallengeService.isCompletedToday;
    final accent = completed ? const Color(0xFF76DAB1) : const Color(0xFFFFC26B);
    return ArcadePressable(
      onTap: onTap,
      child: ArcadeSurface(
        accent: accent,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    LocaleKeys.dailyTitle.tr(),
                    style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.3),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: DailyStreakLabel(streak: DailyChallengeService.currentStreak)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ExcludeSemantics(child: GameArtwork(game: game.app, size: 80)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        completed ? LocaleKeys.dailyComeBack.tr() : game.localizedGoal,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFAEC1D5), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ExcludeSemantics(
                  child: ArcadeBadge(
                    icon: completed ? Icons.check_rounded : Icons.chevron_right_rounded,
                    color: accent,
                    size: 34,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DailyChallengeTag(completed: completed),
          ],
        ),
      ),
    );
  }
}
