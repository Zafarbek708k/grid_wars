import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/extensions/context_extension.dart';
import 'package:grid_wars/core/widgets/game_artwork.dart';

class InActiveGameCard extends StatelessWidget {
  const InActiveGameCard({super.key, required this.item});
  final HomeScreenApps item;

  @override
  Widget build(BuildContext context) {
    final accent = gameAccentColor(item);
    return Semantics(
      label: '${item.name}, ${LocaleKeys.comingSoon.tr()}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23),
          gradient: LinearGradient(
            colors: [
              Color.alphaBlend(accent.withValues(alpha: 0.13), const Color(0xff243344)),
              const Color(0xff15202e),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.8),
          boxShadow: [
            BoxShadow(color: Color.lerp(accent, const Color(0xff0c1729), .7)!, offset: const Offset(0, 4)),
            const BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(3, 7)),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(5, 4, 5, 9),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: GameArtwork(game: item, size: constraints.maxWidth * 0.9, dimmed: true),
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
                            color: Colors.white60,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      LocaleKeys.comingSoon.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white38, fontSize: 9, height: 1),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.4)),
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(Icons.lock_rounded, size: 12, color: Colors.white60),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
