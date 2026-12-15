import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';

class DailyChallengeTag extends StatelessWidget {
  const DailyChallengeTag({super.key, required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final color = completed ? const Color(0xFF8BE3B7) : const Color(0xFFFFD28B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1A2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(completed ? Icons.verified_rounded : Icons.bolt_rounded, color: color, size: 15),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              (completed ? LocaleKeys.dailyCompleted : LocaleKeys.dailyToday).tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class DailyStreakLabel extends StatelessWidget {
  const DailyStreakLabel({super.key, required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFFB76C), size: 18),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            LocaleKeys.dailyDays.tr(namedArgs: {'n': '$streak'}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFFFD9A3), fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
