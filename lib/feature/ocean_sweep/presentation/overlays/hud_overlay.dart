import 'package:flutter/material.dart';
import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import '../blocs/ocean_session_cubit/ocean_session_cubit.dart';

/// Readouts wrap within the space left by the always-visible pause control.
/// IgnorePointer keeps all decorative areas transparent to swimming gestures.
class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.state, required this.onPause});
  final OceanSessionState state;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: IgnorePointer(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Pill(icon: Icons.recycling, label: '${state.score}'),
                    _Pill(label: 'Lv. ${state.level}'),
                    if (state.hasShield)
                      _Pill(icon: Icons.shield, label: '${state.shieldSecondsLeft}s', color: const Color(0xFF26C6DA)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox.square(
              dimension: 44,
              child: Center(
                child: ClayIconButton(
                  icon: Icons.pause,
                  onTap: onPause,
                  color: gameAccentColor(HomeScreenApps.oceanSweep),
                  size: 36,
                  iconSize: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.icon, this.color});
  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: (color ?? Colors.black).withValues(alpha: .45),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17, color: Colors.white), const SizedBox(width: 5)],
        Flexible(
          child: Text(
            label,
            softWrap: true,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
      ],
    ),
  );
}
