import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/nav_bar_item.dart';

class ArcadeNavigationBar extends StatelessWidget {
  const ArcadeNavigationBar({super.key, required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _colors = [Color(0xFF54CDED), Color(0xFFFFBC59), Color(0xFFB498FF)];
  static const _icons = [Icons.sports_esports_rounded, Icons.emoji_events_rounded, Icons.person_rounded];
  static const _titles = [LocaleKeys.home, LocaleKeys.dailyTab, LocaleKeys.profile];

  @override
  Widget build(BuildContext context) {
    final extraTextHeight = (MediaQuery.textScalerOf(context).scale(10) - 10).clamp(0.0, double.infinity);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: const SizedBox.expand()),
            ),
          ),
          ArcadeSurface(
            accent: _colors[currentIndex],
            radius: 23,
            depth: 4,
            glass: true,
            child: SizedBox(
              height: 59 + extraTextHeight * 1.5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Row(
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: NavItemWidget(
                        value: index,
                        groupValue: currentIndex,
                        title: _titles[index].tr(),
                        icon: _icons[index],
                        color: _colors[index],
                        onTap: () {
                          if (index == currentIndex) return;
                          HapticFeedback.selectionClick();
                          onSelected(index);
                        },
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
