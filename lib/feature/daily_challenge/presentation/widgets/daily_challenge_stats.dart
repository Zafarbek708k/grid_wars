import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';

class DailyChallengeStats extends StatelessWidget {
  const DailyChallengeStats({super.key, required this.streak, required this.best, required this.total});

  final int streak;
  final int best;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Stat(
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFFAF66),
            label: LocaleKeys.dailyStreak.tr(),
            value: streak,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            icon: Icons.emoji_events_rounded,
            color: const Color(0xFFFFCE75),
            label: LocaleKeys.dailyBest.tr(),
            value: best,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            icon: Icons.done_all_rounded,
            color: const Color(0xFF8EE0BC),
            label: LocaleKeys.dailyTotal.tr(),
            value: total,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.label, required this.value});

  final IconData icon;
  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return ArcadeSurface(
      accent: color,
      radius: 20,
      depth: 4,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            ExcludeSemantics(
              child: ArcadeBadge(icon: icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              '$value',
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFAFC1D6), fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
