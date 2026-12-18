import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/router/app_router.dart';
import 'package:grid_wars/feature/home/presentation/widgets/inactive_game_card.dart';
import 'package:grid_wars/feature/home/presentation/widgets/play_card.dart';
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
    final inactiveGames = HomeScreenApps.values.where((game) => !game.isActive).toList(growable: false);

    return AppScreen(
      appBarHorizontalPadding: 0,
      title: LocaleKeys.homeScreen.tr(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const columns = 3;
          const spacing = 12.0;
          final tileWidth = (constraints.maxWidth - 24 - spacing * (columns - 1)) / columns;
          final scaler = MediaQuery.textScalerOf(context);
          final extraLabelHeight = (scaler.scale(11) * 2.3 - 27).clamp(0.0, double.infinity);
          final extraBadgeHeight = (scaler.scale(9) - 9).clamp(0.0, double.infinity);
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 160),
            itemCount: activeGames.length + inactiveGames.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              mainAxisExtent: tileWidth / .86 + extraLabelHeight + extraBadgeHeight,
            ),
            itemBuilder: (context, index) {
              if (index >= activeGames.length) {
                return InActiveGameCard(item: inactiveGames[index - activeGames.length]);
              }
              final (item, route) = activeGames[index];
              return PlayCard(
                item: item,
                onTap: () async {
                  await Navigator.of(context, rootNavigator: true).pushNamed(route);
                  if (mounted) setState(() {});
                },
              );
            },
          );
        },
      ),
    );
  }
}
