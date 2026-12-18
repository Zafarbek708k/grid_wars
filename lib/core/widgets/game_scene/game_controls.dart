import 'package:flutter/material.dart';
import '../../enums/home_screen_apps.dart';
import '../buttons/arcade_pressable.dart';
import 'game_palette.dart';

class GameAction extends StatelessWidget {
  const GameAction({
    super.key,
    required this.game,
    required this.label,
    required this.onTap,
    this.icon = Icons.refresh_rounded,
    this.primary = true,
  });
  final HomeScreenApps game;
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: palette.surface(light: primary, radius: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 21, color: primary ? palette.base : palette.paper),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              style: TextStyle(
                color: primary ? palette.base : palette.paper,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
    return onTap == null
        ? Opacity(opacity: .5, child: content)
        : ArcadePressable(radius: 16, onTap: onTap!, child: content);
  }
}

class GameStat extends StatelessWidget {
  const GameStat({super.key, required this.game, required this.label, required this.value});
  final HomeScreenApps game;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(game);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: palette.surface(radius: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.accent, fontSize: 10, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 26,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(color: palette.paper, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
