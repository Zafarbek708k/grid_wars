import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import '../blocs/ocean_stats_cubit/ocean_stats_cubit.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.score,
    required this.onPlayAgain,
    required this.onExit,
    required this.onShowLeaderboard,
  });
  final int score;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;
  final VoidCallback onShowLeaderboard;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0x990A2534),
    child: GameResultDialog(
      game: HomeScreenApps.oceanSweep,
      title: LocaleKeys.gameOver.tr(),
      onReplay: onPlayAgain,
      onHome: onExit,
      details: [
        GameStat(game: HomeScreenApps.oceanSweep, label: LocaleKeys.score.tr(), value: '$score'),
        BlocBuilder<OceanStatsCubit, OceanStatsState>(
          builder: (context, state) => Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              state.lastIsNewHighScore ? 'gameUi.newRecord'.tr() : '${'game2048Ui.best'.tr()}: ${state.highScore}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9BE4D4), fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 18),
        GameAction(
          game: HomeScreenApps.oceanSweep,
          label: 'gameUi.leaderboard'.tr(),
          icon: Icons.leaderboard_rounded,
          primary: false,
          onTap: onShowLeaderboard,
        ),
      ],
    ),
  );
}
