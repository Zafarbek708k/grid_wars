import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A pointer belongs to the first control it touches, even if it slides
/// outside. The opposite hand can still jump or shoot independently.
class GameControls extends StatelessWidget {
  const GameControls({
    super.key,
    required this.steer,
    required this.jump,
    required this.fireDown,
    required this.fireUp,
    required this.ammo,
    required this.openAmmo,
  });

  final ValueChanged<double> steer;
  final VoidCallback jump, fireDown, fireUp, openAmmo;
  final int ammo;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff173749), Color(0xff071722)],
      ),
      border: Border(top: BorderSide(color: Color(0xff4c788f), width: 1.5)),
    ),
    child: LayoutBuilder(
      builder: (_, box) {
        final d = math.min(box.maxHeight - 8, box.maxWidth / 3.7).clamp(0.0, 116.0);
        if (d < 1) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: math.min(box.maxWidth * .05, 40)),
          child: Row(
            children: [
              _KeyCap(
                diameter: d * .87,
                icon: Icons.keyboard_double_arrow_up_rounded,
                label: 'runner.jump'.tr(),
                light: const Color(0xffffe46b),
                dark: const Color(0xffed842c),
                down: jump,
              ),
              SizedBox(width: d * .21),
              _KeyCap(
                diameter: d * .73,
                icon: ammo == 0 ? Icons.add_rounded : Icons.bolt_rounded,
                label: ammo == 0 ? 'runner.refill'.tr() : 'runner.fire'.tr(args: [ammo.toString()]),
                light: const Color(0xff91faff),
                dark: const Color(0xff138fc2),
                down: ammo == 0 ? openAmmo : fireDown,
                up: fireUp,
                count: ammo,
              ),
              const Spacer(),
              _Stick(diameter: d, steer: steer),
            ],
          ),
        );
      },
    ),
  );
}

class _KeyCap extends StatefulWidget {
  const _KeyCap({
    required this.diameter,
    required this.icon,
    required this.light,
    required this.dark,
    required this.down,
    required this.label,
    this.up,
    this.count,
  });
  final double diameter;
  final IconData icon;
  final Color light, dark;
  final String label;
  final VoidCallback down;
  final VoidCallback? up;
  final int? count;

  @override
  State<_KeyCap> createState() => _KeyCapState();
}

class _KeyCapState extends State<_KeyCap> {
  int? pointer;

  void _release(PointerEvent event) {
    if (!mounted || pointer != event.pointer) return;
    setState(() => pointer = null);
    widget.up?.call();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter;
    final pressed = pointer != null;
    return Semantics(
      button: true,
      label: widget.label,
      onTap: () {
        widget.down();
        widget.up?.call();
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          if (pointer != null) return;
          setState(() => pointer = e.pointer);
          HapticFeedback.selectionClick();
          widget.down();
        },
        onPointerUp: _release,
        onPointerCancel: _release,
        child: SizedBox.square(
          dimension: d,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: DecoratedBox(decoration: _rim(widget.light))),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 65),
                top: d * (pressed ? .14 : .08),
                child: Container(
                  width: d * .80,
                  height: d * .80,
                  decoration: _cap(widget.light, widget.dark, pressed ? 1 : d * .06),
                  child: Icon(widget.icon, size: d * .53, color: const Color(0xff0b2c3e)),
                ),
              ),
              if (widget.count != null)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    alignment: Alignment.center,
                    width: d * .38,
                    height: d * .33,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: widget.light),
                      color: const Color(0xff071e33),
                    ),
                    child: FittedBox(
                      child: Text(
                        '${widget.count}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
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

BoxDecoration _rim(Color accent) => BoxDecoration(
  shape: BoxShape.circle,
  border: Border.all(color: accent.withValues(alpha: .45), width: 1.5),
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xff061722), Color(0xff23465b)],
  ),
  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3))],
);

BoxDecoration _cap(Color light, Color dark, double depth) => BoxDecoration(
  shape: BoxShape.circle,
  border: Border.all(color: Colors.white38, width: 1.4),
  gradient: RadialGradient(
    center: const Alignment(-.3, -.65),
    radius: 1.25,
    colors: [Color.lerp(light, Colors.white, .6)!, light, dark],
  ),
  boxShadow: [BoxShadow(color: Color.lerp(dark, Colors.black, .48)!, offset: Offset(0, depth))],
);

class _Stick extends StatefulWidget {
  const _Stick({required this.diameter, required this.steer});
  final double diameter;
  final ValueChanged<double> steer;

  @override
  State<_Stick> createState() => _StickState();
}

class _StickState extends State<_Stick> {
  int? pointer;
  Offset knob = Offset.zero;

  void _move(PointerEvent e) {
    if (!mounted || e.pointer != pointer) return;
    final radius = widget.diameter / 2;
    final vector = e.localPosition - Offset(radius, radius);
    final travel = radius * .5;
    setState(() => knob = vector / math.max(travel, vector.distance));
    // Vertical drift should not slow a horizontal run. A small dead zone
    // lets the thumb rest on the stick without moving the player.
    final x = (vector.dx / travel).clamp(-1.0, 1.0);
    widget.steer(x.abs() < .17 ? 0 : x.sign * ((x.abs() - .17) / .83));
  }

  void _release(PointerEvent e) {
    if (!mounted || e.pointer != pointer) return;
    setState(() {
      pointer = null;
      knob = Offset.zero;
    });
    widget.steer(0);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter;
    const light = Color(0xff69e6f2);
    return Semantics(
      label: 'runner.steer'.tr(),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          if (pointer != null) return;
          pointer = e.pointer;
          _move(e);
        },
        onPointerMove: _move,
        onPointerUp: _release,
        onPointerCancel: _release,
        child: Container(
          width: d,
          height: d,
          decoration: _rim(light),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: d * .76,
                height: d * .76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white12),
                ),
              ),
              for (final side in [-1, 1])
                Align(
                  alignment: Alignment(side * 1.03, 0),
                  child: Icon(
                    side < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    size: d * .28,
                    color: knob.dx * side > .17 ? Colors.white : light,
                  ),
                ),
              AnimatedContainer(
                duration: pointer == null ? const Duration(milliseconds: 120) : Duration.zero,
                curve: Curves.easeOut,
                transform: Matrix4.translationValues(knob.dx * d * .25, knob.dy * d * .25, 0),
                width: d * .49,
                height: d * .49,
                decoration: _cap(light, const Color(0xff226b91), d * .045),
                child: Icon(Icons.drag_indicator_rounded, size: d * .26, color: const Color(0xff194a60)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
