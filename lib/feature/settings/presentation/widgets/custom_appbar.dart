import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.centerTitle = false,
    this.elevation = 0,
    this.scrolledUnderElevation = 0,
    this.icon = Icons.sports_esports_rounded,
    this.accent = const Color(0xFF73DFFF),
  });

  final String title;
  final List<Widget> actions;
  final bool centerTitle;
  final double elevation;
  final double scrolledUnderElevation;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final canGoBack = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: ArcadeSurface(
        accent: accent,
        radius: 24,
        depth: 4,
        child: AppBar(
          toolbarHeight: 72,
          automaticallyImplyLeading: false,
          elevation: elevation,
          scrolledUnderElevation: scrolledUnderElevation,
          centerTitle: centerTitle,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          leadingWidth: 64,
          leading: Center(
            child: canGoBack
                ? Tooltip(
                    message: MaterialLocalizations.of(context).backButtonTooltip,
                    child: ArcadePressable(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: ArcadeBadge(icon: Icons.arrow_back_rounded, color: accent, size: 44),
                    ),
                  )
                : ExcludeSemantics(
                    child: ArcadeBadge(icon: icon, color: accent, size: 44),
                  ),
          ),
          titleSpacing: 2,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LocaleKeys.appName.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.8),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            ...actions,
            if (actions.isEmpty)
              Center(
                child: Tooltip(
                  message: LocaleKeys.offlineReady.tr(),
                  child: Container(
                    margin: const EdgeInsets.only(right: 14),
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1B2B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.24)),
                    ),
                    child: Icon(Icons.wifi_off_rounded, color: accent, size: 19),
                  ),
                ),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(86);
}
