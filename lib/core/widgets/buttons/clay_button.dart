import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/app_colors.dart';
import 'package:grid_wars/core/extensions/context_extension.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';

/// A claymorphic action button — puffy, colorful, dual-shadow depth —
/// matching the style used for the Home screen's game tiles. Used for both
/// full-width reset buttons ([expand]) and compact dialog actions
/// ([compact]).
class ClayButton extends StatelessWidget {
  const ClayButton({
    super.key,
    required this.onTap,
    required this.label,
    this.icon,
    this.color = AppColors.cyan,
    this.expand = false,
    this.compact = false,
    this.wrapLabel = false,
  });

  final VoidCallback onTap;
  final String label;
  final IconData? icon;
  final Color color;
  final bool expand;
  final bool compact;

  /// Allows full labels on content-sized buttons, without changing fixed bars.
  final bool wrapLabel;

  @override
  Widget build(BuildContext context) {
    final double fontSize = compact ? 13 : 15;
    final double iconSize = compact ? 18 : 20;
    final double radius = compact ? 14 : 16;

    return AnimatedButton(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 16 : 20,
          vertical: compact ? 12 : 13,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.9),
              color.withValues(alpha: 0.58),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: compact ? 10 : 14,
              offset: Offset(compact ? 3 : 4, compact ? 5 : 6),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.15),
              blurRadius: compact ? 8 : 10,
              offset: const Offset(-3, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: iconSize),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: wrapLabel ? TextOverflow.clip : TextOverflow.ellipsis,
                textAlign: wrapLabel ? TextAlign.center : null,
                softWrap: wrapLabel ? true : null,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: fontSize,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A circular claymorphic icon-only button — same puffy depth as
/// [ClayButton] — for back/pause/close actions where a label doesn't fit
/// (e.g. an AppBar's leading slot).
class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color = AppColors.cyan,
    this.size = 24,
    this.iconSize = 18,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return AnimatedButton(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.9),
              color.withValues(alpha: 0.58),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(3, 4),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(-2, -2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}

/// Compact square back button for game AppBars.
///
/// This is intentionally separate from [ClayIconButton], because circular
/// icon buttons are also used as in-game controls. Keeping the AppBar version
/// separate lets those controls keep their larger touch targets while every
/// game uses the same small, sculpted back affordance.
class ClayBackButton extends StatelessWidget {
  const ClayBackButton({
    super.key,
    required this.onTap,
    this.color = AppColors.cyan,
    this.size = 30,
    this.iconSize = 16,
  });

  final VoidCallback onTap;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final double visualIconSize = size < 24 ? size * 0.58 : iconSize;
    final double radius = (size * 0.27).clamp(5.0, 8.0).toDouble();
    final double depth = (size * 0.1).clamp(1.0, 3.0).toDouble();
    final double shadowBlur = (size * 0.27).clamp(2.0, 8.0).toDouble();

    return Center(
      child: SizedBox.square(
        dimension: size,
        child: Tooltip(
          message: MaterialLocalizations.of(context).backButtonTooltip,
          child: AnimatedButton(
            onTap: onTap,
            scaleValue: 0.92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(color, Colors.white, 0.2)!,
                    color,
                    Color.lerp(color, Colors.black, 0.3)!,
                  ],
                  stops: const [0, 0.48, 1],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.42),
                  width: size < 20 ? 0.8 : 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(color, Colors.black, 0.7)!,
                    blurRadius: 0,
                    offset: Offset(0, depth),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: shadowBlur,
                    offset: Offset(size * 0.03, size * 0.16),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.18),
                    blurRadius: (size * 0.17).clamp(1.0, 5.0).toDouble(),
                    offset: Offset(-size * 0.07, -size * 0.07),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: size * 0.1,
                    left: size * 0.2,
                    right: size * 0.2,
                    child: Container(
                      height: (size * 0.05).clamp(0.8, 1.5).toDouble(),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, size * 0.05),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: visualIconSize,
                      color: Colors.black.withValues(alpha: 0.28),
                    ),
                  ),
                  Icon(
                    Icons.arrow_back_rounded,
                    size: visualIconSize,
                    color: Colors.white,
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

/// The center-docked "reset game" FAB every simple game page uses, styled
/// with that game's [color] and positioned with the standard bottom-safe-area
/// margin.
class ClayResetButton extends StatelessWidget {
  const ClayResetButton({
    super.key,
    required this.onTap,
    required this.label,
    this.color = AppColors.cyan,
  });

  final VoidCallback onTap;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      margin: EdgeInsets.fromLTRB(16, 0, 16, context.padding.bottom + 12),
      child: ClayButton(
        onTap: onTap,
        label: label,
        icon: Icons.refresh,
        color: color,
        expand: true,
      ),
    );
  }
}
