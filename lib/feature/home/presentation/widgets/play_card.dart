import 'package:flutter/material.dart';
import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/extensions/context_extension.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/core/widgets/game_artwork.dart';
import 'package:grid_wars/feature/home/presentation/widgets/rating_stars.dart';

class PlayCard extends StatelessWidget {
  const PlayCard({super.key, required this.onTap, required this.item});
  final VoidCallback onTap;
  final HomeScreenApps item;

  @override
  Widget build(BuildContext context) {
    final accent = gameAccentColor(item);
    return Semantics(
      button: true,
      label: item.name,
      child: AnimatedButton(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(accent.withValues(alpha: 0.5), const Color(0xff243344)),
                Color.alphaBlend(accent.withValues(alpha: 0.13), const Color(0xff15202e)),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: accent.withValues(alpha: .85), width: 1.8),
            boxShadow: [
              BoxShadow(color: Color.lerp(accent, const Color(0xff0c1729), .64)!, offset: const Offset(0, 4)),
              const BoxShadow(color: Color(0x55000000), blurRadius: 14, offset: Offset(3, 7)),
              BoxShadow(color: accent.withValues(alpha: .22), blurRadius: 17, offset: const Offset(-2, -2)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [Color(0x33FFFFFF), Color(0x00FFFFFF), Color(0x18001938)],
                            stops: [0, .48, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -24,
                    right: -19,
                    width: 108,
                    height: 108,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [accent.withValues(alpha: 0.28), Colors.transparent]),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 10,
                    right: 10,
                    height: 1,
                    child: ColoredBox(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 9),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: GameArtwork(game: item, size: constraints.maxWidth * 0.9),
                          ),
                        ),
                        const SizedBox(height: 2),
                        SizedBox(
                          height: (MediaQuery.textScalerOf(context).scale(11) * 2.3).clamp(27.0, double.infinity),
                          child: Center(
                            child: Text(
                              item.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                height: 1.15,
                                letterSpacing: 0.1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        RatingStars(rating: item.rating, size: 9, spacing: 1.5),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 17,
                    right: 17,
                    height: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          colors: [Colors.transparent, accent, Colors.transparent],
                          stops: [0, .5, 1],
                        ),
                      ),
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
