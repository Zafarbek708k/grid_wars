import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';

class DailyChallengeWeek extends StatelessWidget {
  const DailyChallengeWeek({super.key, required this.days});

  final List<bool> days;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return ArcadeSurface(
      accent: const Color(0xFFFFBA6B),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.dailyWeek.tr(),
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            LocaleKeys.dailyWeekHint.tr(),
            style: const TextStyle(color: Color(0xFFAFC1D6), fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(days.length, (index) {
              final date = DateTime(now.year, now.month, now.day - (days.length - 1 - index));
              final today = index == days.length - 1;
              final done = days[index];
              return Expanded(
                child: Semantics(
                  label:
                      '${DateFormat.yMMMd(context.locale.toString()).format(date)}, '
                      '${(done ? LocaleKeys.dailyDone : LocaleKeys.dailyPending).tr()}',
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        Container(
                          width: 32,
                          height: 34,
                          margin: const EdgeInsets.only(bottom: 9),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: done
                                  ? [const Color(0xFFFFD591), const Color(0xFFE78942)]
                                  : [const Color(0xFF23384D), const Color(0xFF101C2D)],
                            ),
                            border: Border.all(color: today ? const Color(0xFFFFCC80) : Colors.white12),
                            boxShadow: [
                              BoxShadow(
                                color: done ? const Color(0xFF874B28) : const Color(0xFF080F1B),
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            done ? Icons.check_rounded : Icons.remove_rounded,
                            size: 19,
                            color: done ? const Color(0xFF6D3A1A) : const Color(0xFF5D748D),
                          ),
                        ),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: today ? const Color(0xFFFFD591) : const Color(0xFF91A8C1),
                            fontWeight: today ? FontWeight.w900 : FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
