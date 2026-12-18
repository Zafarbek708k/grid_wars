import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/ocean_sweep/presentation/blocs/ocean_stats_cubit/ocean_stats_cubit.dart';

/// Shown before a run starts. Asks for a one-time nickname, then shows the
/// current best score and a Play button.
class MenuOverlay extends StatefulWidget {
  const MenuOverlay({super.key, required this.onPlay, required this.onShowLeaderboard});

  final VoidCallback onPlay;
  final VoidCallback onShowLeaderboard;

  @override
  State<MenuOverlay> createState() => _MenuOverlayState();
}

class _MenuOverlayState extends State<MenuOverlay> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<OceanStatsCubit>().state.nickname);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePlay() {
    final OceanStatsCubit statsCubit = context.read<OceanStatsCubit>();
    final String nickname = _controller.text.trim();
    if (nickname.isEmpty) return;
    if (nickname != statsCubit.state.nickname) statsCubit.saveNickname(nickname);
    widget.onPlay();
  }

  @override
  Widget build(BuildContext context) {
    return GameBackdrop(
      game: HomeScreenApps.oceanSweep,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    HomeScreenApps.oceanSweep.artwork,
                    width: 150,
                    height: 150,
                    cacheWidth: 384,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'OCEAN SWEEP',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 30, letterSpacing: 2),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'gameUi.oceanHint'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 22),
                  BlocBuilder<OceanStatsCubit, OceanStatsState>(
                    builder: (context, state) {
                      if (!state.needsNickname) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Text(
                            '${'game2048Ui.best'.tr()}: ${state.highScore}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: TextField(
                          controller: _controller,
                          textAlign: TextAlign.center,
                          maxLength: 12,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'gameUi.nickname'.tr(),
                            hintStyle: const TextStyle(color: Colors.white54),
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.08),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(
                    width: 220,
                    child: GameAction(
                      game: HomeScreenApps.oceanSweep,
                      label: LocaleKeys.play.tr(),
                      onTap: _handlePlay,
                      icon: Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: widget.onShowLeaderboard,
                    child: Text(
                      'gameUi.leaderboard'.tr(),
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
