import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/ads/admob_config.dart';
import 'package:grid_wars/core/ads/native_home_ad_card.dart';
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
          final totalCount = activeGames.length + inactiveGames.length;
          final adEnabled = AdMobConfig.nativeId != null;
          final adPosition = totalCount > 6 ? 6 : totalCount;
          final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: tileWidth / .86 + extraLabelHeight,
          );

          Widget buildTile(int index) {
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
          }

          Widget grid(int start, int count, {required EdgeInsets padding}) => SliverPadding(
            padding: padding,
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((_, index) => buildTile(start + index), childCount: count),
              gridDelegate: gridDelegate,
            ),
          );

          return CustomScrollView(
            slivers: [
              if (!adEnabled)
                grid(0, totalCount, padding: const EdgeInsets.fromLTRB(12, 12, 12, 160))
              else ...[
                if (adPosition > 0) grid(0, adPosition, padding: const EdgeInsets.fromLTRB(12, 12, 12, 8)),
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
                  sliver: SliverToBoxAdapter(child: NativeHomeAdCard()),
                ),
                if (adPosition < totalCount)
                  grid(adPosition, totalCount - adPosition, padding: const EdgeInsets.fromLTRB(12, 8, 12, 160)),
              ],
            ],
          );
        },
      ),
    );
  }
}
