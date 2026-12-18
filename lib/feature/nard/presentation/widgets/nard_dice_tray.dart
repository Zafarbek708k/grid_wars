import 'package:flutter/material.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_palette.dart';

class NardDiceTray extends StatelessWidget {
  const NardDiceTray({super.key, required this.first, required this.second, required this.rollKey});
  final int first;
  final int second;
  final Object rollKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: GamePalette.forGame(HomeScreenApps.nard).surface(light: true, radius: 28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const RadialGradient(colors: [Color(0xFFB33845), Color(0xFF771A2B)]),
          border: Border.all(color: const Color(0xFF692534), width: 3),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(rollKey),
            tween: Tween(begin: -.12, end: 0),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, angle, child) => Transform.rotate(angle: angle, child: child),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_Die(first), const SizedBox(width: 24), _Die(second)],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Die extends StatelessWidget {
  const _Die(this.value);
  final int value;
  static const layouts = [
    <Alignment>[],
    [Alignment.center],
    [Alignment.topLeft, Alignment.bottomRight],
    [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
    [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight],
    [Alignment.topLeft, Alignment.topRight, Alignment.center, Alignment.bottomLeft, Alignment.bottomRight],
    [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.centerLeft,
      Alignment.centerRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
  ];

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value',
    child: Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFAE6), Color(0xFFFFE8BF), Color(0xFFD8AE78)],
        ),
        border: Border.all(color: const Color(0xFFFFF6D8)),
        boxShadow: const [
          BoxShadow(color: Color(0xFF9E6A46), offset: Offset(0, 5)),
          BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(2, 9)),
        ],
      ),
      child: Stack(
        children: layouts[value.clamp(1, 6)]
            .map(
              (a) => Align(
                alignment: a,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(center: Alignment.topLeft, colors: [Color(0xFF6F1526), Color(0xFFC23C42)]),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    ),
  );
}
