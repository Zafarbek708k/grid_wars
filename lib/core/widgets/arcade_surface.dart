import 'package:flutter/material.dart';

/// A lit face above a darker rim, shared by the library's raised controls.
class ArcadeSurface extends StatelessWidget {
  const ArcadeSurface({
    super.key,
    required this.child,
    this.accent = const Color(0xFF76DFFF),
    this.radius = 26,
    this.padding = EdgeInsets.zero,
    this.depth = 5,
    this.glass = false,
  });

  final Widget child;
  final Color accent;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double depth;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: const Color(0xFF080F1C).withValues(alpha: glass ? 0.12 : 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.38), blurRadius: 22, offset: const Offset(0, 12)),
          BoxShadow(color: accent.withValues(alpha: 0.09), blurRadius: 16, offset: const Offset(-3, -3)),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: depth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(accent.withValues(alpha: 0.18), const Color(0xFF2C3E56)),
                const Color(0xFF172537),
                const Color(0xFF111C2D),
              ].map((color) => color.withValues(alpha: glass ? 0.82 : 1)).toList(),
              stops: const [0, 0.54, 1],
            ),
            border: Border.all(color: Color.lerp(accent, Colors.white, 0.45)!.withValues(alpha: 0.25)),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A small sculpted emblem with an extruded symbol and a studio highlight.
class ArcadeBadge extends StatelessWidget {
  const ArcadeBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
    this.iconSize,
    this.active = true,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final tint = active ? color : const Color(0xFF7791AD);
    final symbolSize = iconSize ?? size * 0.56;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(tint, Colors.white, active ? 0.38 : 0.08)!,
              tint,
              Color.lerp(tint, const Color(0xFF081424), 0.42)!,
            ],
            stops: const [0, 0.48, 1],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: active ? 0.48 : 0.16)),
          boxShadow: [
            BoxShadow(color: Color.lerp(tint, Colors.black, 0.7)!, offset: const Offset(0, 4)),
            BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 9, offset: const Offset(1, 7)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              left: size * 0.19,
              right: size * 0.19,
              child: Container(
                height: 2,
                decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, 2.5),
              child: Icon(icon, size: symbolSize, color: Colors.black.withValues(alpha: 0.3)),
            ),
            Icon(icon, size: symbolSize, color: active ? const Color(0xFFF5FDFF) : const Color(0xFFD1DFEA)),
          ],
        ),
      ),
    );
  }
}
