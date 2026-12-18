import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';
import 'package:grid_wars/feature/daily_challenge/domain/services/daily_challenge_service.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_stats.dart';
import 'package:grid_wars/feature/navigation/presentation/blocs/navigator_cubit.dart';

class DailyChallengeSummaryCard extends StatelessWidget {
  const DailyChallengeSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          ArcadePressable(
            onTap: () => context.read<BottomNavigationBarCubit>().changeIndex(1),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
              child: Row(
                children: [
                  const ExcludeSemantics(
                    child: ArcadeBadge(icon: Icons.emoji_events_rounded, color: Color(0xFFFFC776), size: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      LocaleKeys.dailyTitle.tr(),
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFFFFC776)),
                ],
              ),
            ),
          ),
          DailyChallengeStats(
            streak: DailyChallengeService.currentStreak,
            best: DailyChallengeService.longestStreak,
            total: DailyChallengeService.totalCompleted,
          ),
        ],
      ),
    );
  }
}
