import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/extensions/context_extension.dart';
import 'package:grid_wars/core/router/app_router.dart';
import 'package:grid_wars/feature/daily_challenge/presentation/widgets/daily_challenge_teaser.dart';
import 'package:grid_wars/feature/home/presentation/widgets/inactive_game_card.dart';
import 'package:grid_wars/feature/home/presentation/widgets/play_card.dart';
import 'package:grid_wars/feature/navigation/presentation/blocs/navigator_cubit.dart';
import 'package:grid_wars/feature/settings/presentation/widgets/app_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static final List<(HomeScreenApps item, String route)> _activeGames = [
    (HomeScreenApps.farmstead, AppRouter.farmstead),
    (HomeScreenApps.mario2D, AppRouter.platformer),
    (HomeScreenApps.ticTacToe, AppRouter.xAndO),
    (HomeScreenApps.game2048, AppRouter.game2048),
    (HomeScreenApps.math, AppRouter.mental),
    (HomeScreenApps.fifteenPuzzle, AppRouter.puzzle15),
    (HomeScreenApps.sudoku, AppRouter.sudoku),
    (HomeScreenApps.nard, AppRouter.nard),
    (HomeScreenApps.wordSearch, AppRouter.wordSearch),
    (HomeScreenApps.minesweeper, AppRouter.minesweeper),
    (HomeScreenApps.oceanSweep, AppRouter.oceanSweep),
    (HomeScreenApps.snake, AppRouter.snake),
    (HomeScreenApps.hangman, AppRouter.hangman),
    (HomeScreenApps.tetris, AppRouter.tetris),
    (HomeScreenApps.bubbleShooter, AppRouter.bubbleShooter),
    (HomeScreenApps.chess, AppRouter.chess),
  ];

  @override
  Widget build(BuildContext context) {
    final activeGames = _activeGames.where((entry) => entry.$1.isActive).toList(growable: false);
    final List<HomeScreenApps> inactiveGames = HomeScreenApps.values.where((e) => !e.isActive).toList();

    return AppScreen(
      title: LocaleKeys.homeScreen.tr(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: BlocBuilder<BottomNavigationBarCubit, BottomNavigationBarState>(
                builder: (context, _) =>
                    DailyChallengeTeaser(onTap: () => context.read<BottomNavigationBarCubit>().changeIndex(1)),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Text(LocaleKeys.playNow.tr(), style: context.textTheme.bodyMedium),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: activeGames.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.86,
              ),
              itemBuilder: (context, index) {
                final (item, route) = activeGames[index];
                return PlayCard(
                  onTap: () async {
                    await Navigator.of(context, rootNavigator: true).pushNamed(route);
                    if (mounted) setState(() {});
                  },
                  item: item,
                );
              },
            ),
            if (inactiveGames.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Text(LocaleKeys.comingSoon.tr(), style: context.textTheme.bodyMedium),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                itemCount: inactiveGames.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.86,
                ),
                itemBuilder: (context, index) => InActiveGameCard(item: inactiveGames[index]),
              ),
            ],
            const SizedBox(height: 160),
          ],
        ),
      ),
    );
  }
}
