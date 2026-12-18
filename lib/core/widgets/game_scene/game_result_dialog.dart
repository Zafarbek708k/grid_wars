import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../constants/locale_keys.dart';
import '../../enums/home_screen_apps.dart';
import 'game_controls.dart';
import 'game_palette.dart';

class GameResultDialog extends StatelessWidget {
  const GameResultDialog({
    super.key,
    required this.game,
    required this.title,
    required this.onReplay,
    this.onHome,
    this.details = const [],
  });
  final HomeScreenApps game;
  final String title;
  final VoidCallback onReplay;
  final VoidCallback? onHome;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 360 ? 12 : 20, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: DecoratedBox(
          decoration: palette.surface(radius: 28),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 16 : 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(game.artwork, width: 108, height: 108, cacheWidth: 324, excludeFromSemantics: true),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.paper, fontSize: 25, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),
                ...details,
                const SizedBox(height: 20),
                GameAction(game: game, label: LocaleKeys.playAgain.tr(), icon: Icons.replay_rounded, onTap: onReplay),
                const SizedBox(height: 15),
                GameAction(
                  game: game,
                  label: LocaleKeys.backToHome.tr(),
                  icon: Icons.home_rounded,
                  primary: false,
                  onTap:
                      onHome ??
                      () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.pop();
                      },
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
