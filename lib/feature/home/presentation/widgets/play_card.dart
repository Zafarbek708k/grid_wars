import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:grid_wars/core/ads/admob_config.dart';
import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/extensions/context_extension.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/core/widgets/game_artwork.dart';
import 'package:grid_wars/feature/home/presentation/widgets/rating_stars.dart';
import 'rewarded_game_badge.dart';

class PlayCard extends StatelessWidget {
  const PlayCard({super.key, required this.onTap, required this.item});
  final VoidCallback onTap;
  final HomeScreenApps item;

  @override
  Widget build(BuildContext context) {
    final accent = gameAccentColor(item);
    // Reading configuration is side-effect free: the Home grid never requests
    // consent, initializes the SDK, loads ads, or changes navigation behavior.
    final rewarded = item.hasRewardedBonus && AdMobConfig.enabled;
    final rim = rewarded ? RewardedGameBadge.gold : accent;
    return Semantics(
      button: true,
      label: item.name,
      hint: rewarded ? 'ads.gridDescription'.tr() : null,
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
            border: Border.all(
              color: rim.withValues(alpha: rewarded ? .85 : .5),
              width: rewarded ? 1.8 : 1.2,
            ),
            boxShadow: [
              if (rewarded) const BoxShadow(color: Color(0xFF735332), offset: Offset(0, 3)),
              const BoxShadow(color: Color(0x55000000), blurRadius: 14, offset: Offset(3, 7)),
              BoxShadow(
                color: rim.withValues(alpha: rewarded ? .22 : .14),
                blurRadius: 17,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  if (rewarded)
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Color(0x33FFD58B), Color(0x00FFD58B), Color(0x187D5025)],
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
                  Positioned(top: 0, left: 10, right: 10, height: 1, child: ColoredBox(color: Colors.white.withValues(alpha: 0.28))),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 9),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: rewarded ? 15 : 0),
                              child: GameArtwork(game: item, size: constraints.maxWidth * 0.9),
                            ),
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
                  if (rewarded) ...[
                    const PositionedDirectional(
                      top: 7,
                      start: 7,
                      end: 7,
                      child: Align(alignment: AlignmentDirectional.topEnd, child: RewardedGameBadge()),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 17,
                      right: 17,
                      height: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(
                            colors: [Color(0x00FFD58B), RewardedGameBadge.gold, Color(0x00FFD58B)],
                            stops: [0, .5, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
