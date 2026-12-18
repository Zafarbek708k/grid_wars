import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onExit});

  final VoidCallback onResume;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return GameBackdrop(
      game: HomeScreenApps.oceanSweep,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause_circle_filled, color: Colors.white, size: 56),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    child: GameAction(
                      game: HomeScreenApps.oceanSweep,
                      label: LocaleKeys.resume.tr(),
                      onTap: onResume,
                      icon: Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 200,
                    child: GameAction(
                      game: HomeScreenApps.oceanSweep,
                      label: LocaleKeys.exit.tr(),
                      onTap: onExit,
                      icon: Icons.close,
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
