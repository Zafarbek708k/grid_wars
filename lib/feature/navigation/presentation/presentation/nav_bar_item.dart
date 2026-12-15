import 'package:flutter/material.dart';

import 'package:grid_wars/core/widgets/arcade_surface.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';

class NavItemWidget extends StatelessWidget {
  const NavItemWidget({
    super.key,
    required this.value,
    required this.groupValue,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final int value;
  final int groupValue;
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = groupValue == value;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 280);
    return Semantics(
      button: true,
      selected: active,
      label: title,
      onTap: onTap,
      child: ExcludeSemantics(
        child: ArcadePressable(
          onTap: onTap,
          radius: 18,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: active
                    ? [color.withValues(alpha: 0.20), color.withValues(alpha: 0.04)]
                    : [Colors.transparent, Colors.transparent],
              ),
              border: Border.all(color: active ? color.withValues(alpha: 0.25) : Colors.transparent),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSlide(
                  offset: active ? const Offset(0, -0.05) : Offset.zero,
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  child: ArcadeBadge(icon: icon, color: color, size: 28, active: active),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                    color: active ? Colors.white : const Color(0xFF99ADC4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
