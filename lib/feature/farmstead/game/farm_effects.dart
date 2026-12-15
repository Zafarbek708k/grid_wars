import 'dart:math' as math;
import 'package:flutter/painting.dart';
import '../domain/farm_types.dart';
import 'farm_art.dart';
import 'farm_animal_motion.dart';

class FarmEffects {
  final List<_Effect> _active = [];
  final Paint _paint = Paint()..isAntiAlias = true;
  void clear() => _active.clear();
  void add(FarmEvent event, {required bool reduceMotion}) {
    if (!{'collect', 'plant', 'cage', 'waterDone', 'sale', 'buy', 'hungry', 'flee'}.contains(event.key)) return;
    if (_active.length >= 24) _active.removeAt(0);
    _active.add(_Effect(event, reduceMotion));
  }

  void update(double dt) {
    for (final fx in _active) {
      fx.age += dt;
    }
    _active.removeWhere((fx) => fx.age >= fx.duration);
  }

  void render(Canvas c) {
    for (final fx in _active) {
      final e = fx.event, t = (fx.age / fx.duration).clamp(0.0, 1.0);
      final origin = Offset(e.position.x, e.position.y);
      final color = e.key == 'plant'
          ? const Color(0xff4b8d48)
          : e.key == 'waterDone'
          ? const Color(0xff6dbfe7)
          : const Color(0xffffdf7a);
      c.save();
      c.translate(origin.dx, origin.dy);
      if (e.animal != null) {
        final ghost = FarmAnimal(0, e.animal!, FarmPoint(0, 0));
        c.translate(fx.reduceMotion ? 0 : -80 * t, 0);
        c.saveLayer(const Rect.fromLTWH(-40, -45, 85, 85), Paint()..color = Color.fromRGBO(255, 255, 255, 1 - t));
        final pose = FarmAnimalPose(ghost)
          ..clip = FarmAnimalClip.walk
          ..facing = -1
          ..stride = fx.age * 12;
        FarmArt.animal(c, ghost, fx.age * 2, pose: pose, reduceMotion: fx.reduceMotion);
        c.restore();
      } else if (e.key == 'collect' && e.product != null && !fx.reduceMotion) {
        final eased = 1 - math.pow(1 - t, 3).toDouble();
        final destination = const Offset(180, 62) - origin;
        c.translate(destination.dx * eased, destination.dy * eased - math.sin(t * math.pi) * 35);
        c.scale(1 - 0.65 * t);
        FarmArt.product(c, e.product!, fx.age);
      } else {
        _paint
          ..color = color.withValues(alpha: 1 - t)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;
        c.drawCircle(Offset.zero, 8 + (fx.reduceMotion ? 0 : 25 * t), _paint);
        _paint.style = PaintingStyle.fill;
        if (!fx.reduceMotion) {
          for (var i = 0; i < 8; i++) {
            final angle = i * math.pi / 4;
            c.drawCircle(Offset(math.cos(angle) * 35 * t, math.sin(angle) * 35 * t - t * 6), 3 * (1 - t), _paint);
          }
        }
      }
      c.restore();
      if (fx.label != null) {
        fx.label!.paint(c, origin + Offset(-fx.label!.width / 2, -25 - (fx.reduceMotion ? 0 : 24 * t)));
      }
    }
  }
}

class _Effect {
  final FarmEvent event;
  final bool reduceMotion;
  double age = 0;
  late final double duration = reduceMotion ? 0.3 : 0.75;
  late final TextPainter? label = event.key == 'sale' || event.key == 'collect'
      ? (TextPainter(
          text: TextSpan(
            text: '+${event.key == 'collect' ? 1 : event.amount}',
            style: const TextStyle(color: Color(0xff244c39), fontSize: 17, fontWeight: FontWeight.w900),
          ),
          textDirection: TextDirection.ltr,
        )..layout())
      : null;
  _Effect(this.event, this.reduceMotion);
}
