import 'package:grid_wars/core/ads/game_banner_ad.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/blocs/daily_challenge_cubit.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_hero.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_stats.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_week.dart';
import 'package:grid_wars/feature/navigation/presentation/blocs/navigator_cubit.dart';
import 'package:grid_wars/feature/settings/presentation/widgets/app_screen.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => DailyChallengeCubit(), child: const _DailyChallengeView());
  }
}

class _DailyChallengeView extends StatefulWidget {
  const _DailyChallengeView();

  @override
  State<_DailyChallengeView> createState() => _DailyChallengeViewState();
}

class _DailyChallengeViewState extends State<_DailyChallengeView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<DailyChallengeCubit>().refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = ((MediaQuery.sizeOf(context).width - 320) / 2).clamp(0.0, 16.0);
    return BlocListener<BottomNavigationBarCubit, BottomNavigationBarState>(
      listenWhen: (previous, current) => previous.index != current.index && current.index == 1,
      listener: (context, _) => context.read<DailyChallengeCubit>().refresh(),
      child: AppScreen(
        appBarHorizontalPadding: 0,
        title: LocaleKeys.dailyTitle.tr(),
        icon: Icons.emoji_events_rounded,
        accent: const Color(0xFFFFC776),
        body: BlocBuilder<DailyChallengeCubit, DailyChallengeState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(inset, 10, inset, 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    DateFormat('EEEE, d MMMM', context.locale.toString()).format(DateTime.now()),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF98AFC8), fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  DailyChallengeHero(
                    state: state,
                    onPlay: () async {
                      await Navigator.of(context, rootNavigator: true).pushNamed(state.game.route);
                      if (context.mounted) context.read<DailyChallengeCubit>().refresh();
                    },
                  ),
                  const SizedBox(height: 24),
                  BlocSelector<BottomNavigationBarCubit, BottomNavigationBarState, bool>(
                    selector: (s) => s.index == 1,
                    builder: (_, active) => active ? const GameBannerAd() : const SizedBox.shrink(),
                  ),
                  DailyChallengeStats(
                    streak: state.currentStreak,
                    best: state.longestStreak,
                    total: state.totalCompleted,
                  ),
                  const SizedBox(height: 22),
                  DailyChallengeWeek(days: state.lastSevenDays),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
