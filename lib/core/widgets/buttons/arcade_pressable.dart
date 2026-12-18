import 'package:flutter/material.dart';

/// Press depth with native keyboard, focus, hover and tap handling.
class ArcadePressable extends StatefulWidget {
  const ArcadePressable({super.key, required this.onTap, required this.child, this.radius = 24});

  final VoidCallback onTap;
  final Widget child;
  final double radius;

  @override
  State<ArcadePressable> createState() => _ArcadePressableState();
}

class _ArcadePressableState extends State<ArcadePressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 130);
    return AnimatedSlide(
      offset: _pressed ? const Offset(0, 0.02) : Offset.zero,
      duration: duration,
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: duration,
        curve: Curves.easeOut,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
            borderRadius: BorderRadius.circular(widget.radius),
            splashColor: Colors.white12,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
