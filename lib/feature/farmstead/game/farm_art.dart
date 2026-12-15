import 'dart:math' as math;
import 'dart:ui';
import '../domain/farm_types.dart';
import 'farm_animal_motion.dart';
import 'farm_animal_sprites.dart';

/// Shared product art, cached animal sprites and gameplay indicators.
class FarmArt {
  static final Paint _paint = Paint()..isAntiAlias = true;
  static void oval(Canvas c, Rect r, Color color) {
    _paint
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawOval(r, _paint);
  }

  static void circle(Canvas c, double x, double y, double r, Color color) =>
      oval(c, Rect.fromCircle(center: Offset(x, y), radius: r), color);
  static void line(Canvas c, Offset a, Offset b, Color color, [double width = 2]) {
    _paint
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    c.drawLine(a, b, _paint);
    _paint.style = PaintingStyle.fill;
  }

  static void triangle(Canvas c, List<Offset> p, Color color) {
    final path = Path()
      ..moveTo(p[0].dx, p[0].dy)
      ..lineTo(p[1].dx, p[1].dy)
      ..lineTo(p[2].dx, p[2].dy)
      ..close();
    _paint
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawPath(path, _paint);
  }

  static void animal(
    Canvas c,
    FarmAnimal a,
    double time, {
    Offset? at,
    FarmAnimalPose? pose,
    bool reduceMotion = false,
  }) {
    c.save();
    c.translate(at?.dx ?? a.position.x, at?.dy ?? a.position.y);
    final shadow = a.kind == AnimalKind.cow || a.kind == AnimalKind.bear ? 27.0 : 20.0;
    oval(c, Rect.fromLTWH(-shadow, 13, shadow * 2, 10), const Color(0x250b3421));
    final hasSprite = FarmAnimalSprites.instance.draw(c, a.kind, pose: pose, reduceMotion: reduceMotion);
    if (!hasSprite) _fallbackAnimal(c, a, time);
    _animalIndicators(c, a, time);
    c.restore();
  }

  /// Keeps an intelligible silhouette while the menu's atlas Future loads.
  static void _fallbackAnimal(Canvas c, FarmAnimal a, double time) {
    c.save();
    final eating = a.producer && a.target != null && a.actionTime > 0;
    c.translate(0, math.sin(time * (eating ? 9 : 5) + a.id) * (eating ? 2 : 1.3));
    final white = const Color(0xfffff5d9), dark = const Color(0xff293d32);
    if (a.kind == AnimalKind.duck) {
      oval(c, const Rect.fromLTWH(-14, -5, 27, 19), white);
      circle(c, 7, -9, 10, white);
      triangle(c, [const Offset(15, -12), const Offset(25, -7), const Offset(15, -4)], const Color(0xffffaf34));
      oval(c, const Rect.fromLTWH(-11, -1, 16, 10), const Color(0xffeedca4));
      circle(c, 10, -11, 1.6, dark);
      line(c, const Offset(-5, 14), const Offset(-9, 18), const Color(0xffe28a23), 3);
      line(c, const Offset(5, 14), const Offset(9, 18), const Color(0xffe28a23), 3);
    } else if (a.kind == AnimalKind.sheep) {
      for (var i = 0; i < 8; i++) {
        final t = i * math.pi / 4;
        circle(c, math.cos(t) * 10, math.sin(t) * 6 - 1, 8, white);
      }
      oval(c, const Rect.fromLTWH(4, -13, 16, 20), const Color(0xff5b6470));
      circle(c, 16, -7, 1.6, white);
      circle(c, 7, -15, 4, const Color(0xff5b6470));
      for (final x in [-9.0, 7.0]) {
        line(c, Offset(x, 9), Offset(x, 18), dark, 4);
      }
    } else if (a.kind == AnimalKind.cow) {
      oval(c, const Rect.fromLTWH(-19, -10, 36, 26), white);
      oval(c, const Rect.fromLTWH(-15, -8, 14, 14), dark);
      oval(c, const Rect.fromLTWH(0, 2, 10, 12), dark);
      oval(c, const Rect.fromLTWH(7, -19, 20, 24), white);
      oval(c, const Rect.fromLTWH(9, -4, 18, 10), const Color(0xfff4b6ab));
      circle(c, 14, -10, 1.5, dark);
      circle(c, 22, -10, 1.5, dark);
      line(c, const Offset(11, -17), const Offset(8, -24), const Color(0xffd3b77f), 3);
      line(c, const Offset(23, -17), const Offset(26, -24), const Color(0xffd3b77f), 3);
      line(c, const Offset(-11, 12), const Offset(-11, 22), dark, 4);
      line(c, const Offset(11, 12), const Offset(11, 22), dark, 4);
    } else {
      final bear = a.kind == AnimalKind.bear, cat = a.kind == AnimalKind.cat;
      final color = bear
          ? const Color(0xff8b523a)
          : cat
          ? const Color(0xfff5b15d)
          : const Color(0xffc27a4e);
      final r = bear ? 20.0 : 14.0;
      oval(c, Rect.fromLTWH(-r, -7, r * 2, r * 1.4), color);
      circle(c, 8, -12, bear ? 15 : 11, color);
      if (cat) {
        triangle(c, [const Offset(-1, -19), const Offset(0, -31), const Offset(8, -21)], color);
        triangle(c, [const Offset(12, -21), const Offset(21, -30), const Offset(20, -17)], color);
        line(c, const Offset(-12, 1), const Offset(-23, -12), color, 5);
        line(c, const Offset(16, -8), const Offset(28, -10), white, 1);
        line(c, const Offset(16, -6), const Offset(28, -3), white, 1);
      } else {
        circle(c, -1, -23, bear ? 6 : 7, color);
        circle(c, 19, -23, bear ? 6 : 7, color);
        oval(c, const Rect.fromLTWH(8, -10, 13, 9), const Color(0xffe2bf8f));
      }
      circle(c, 5, -14, 1.5, dark);
      circle(c, 14, -14, 1.5, dark);
      circle(c, 11, -7, 2, dark);
      for (final x in [-9.0, 11.0]) {
        line(c, Offset(x, 9), Offset(x, 17), color, 6);
      }
    }
    c.restore();
  }

  static void _animalIndicators(Canvas c, FarmAnimal a, double time) {
    if (a.caged) {
      oval(c, const Rect.fromLTWH(-31, 15, 62, 18), const Color(0xff748880));
      for (var i = 0; i < 6; i++) {
        final x = -30.0 + i * 12;
        line(c, Offset(x, -52), Offset(x, 24), const Color(0xffcbd5d2), 3);
        line(c, Offset(x - 1, -51), Offset(x - 1, 21), const Color(0x88ffffff), 1);
      }
      line(c, const Offset(-30, -52), const Offset(30, -52), const Color(0xffeff4ec), 4);
      line(c, const Offset(-30, 24), const Offset(30, 24), const Color(0xffb6c5bc), 4);
      circle(c, 3, 2, 5, const Color(0xffebbd57));
      line(c, const Offset(3, 1), const Offset(3, 4), const Color(0xff6f5834), 1.5);
    }
    if (a.producer) {
      final hungry = a.hunger < 25;
      if (hungry) {
        circle(c, 0, -53, 6, const Color(0xffed634c));
        line(c, const Offset(0, -56), const Offset(0, -53), const Color(0xffffffff), 1.5);
        circle(c, 0, -50, 0.8, const Color(0xffffffff));
      }
      _paint.color = const Color(0x55000000);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-14, 25, 28, 3), const Radius.circular(2)), _paint);
      _paint.color = hungry ? const Color(0xffed634c) : const Color(0xfff6cf62);
      c.drawRect(Rect.fromLTWH(-14, 25, 28 * a.hunger / 100, 3), _paint);
    }
    if (a.carrying != null) {
      c.save();
      c.translate(-23, -13);
      product(c, a.carrying!, 0);
      c.restore();
    }
    if (a.kind == AnimalKind.dog && a.target != null) {
      _paint
        ..color = const Color(0xffe7c86d)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      c.drawArc(const Rect.fromLTWH(-19, -42, 17, 17), -math.pi / 2, math.pi * 2 * a.actionTime / 8, false, _paint);
      _paint.style = PaintingStyle.fill;
    }
  }

  static void product(Canvas c, ProductKind kind, double time) {
    final cream = const Color(0xffffedbd), white = const Color(0xfffffff2);
    circle(c, 0, 2, 13, const Color(0x25000000));
    if (kind == ProductKind.egg) {
      oval(c, const Rect.fromLTWH(-7, -11, 14, 20), white);
      oval(c, const Rect.fromLTWH(-4, -8, 4, 7), cream);
    }
    if (kind == ProductKind.wool) {
      for (var i = 0; i < 6; i++) {
        final t = i * math.pi / 3;
        circle(c, math.cos(t) * 6, math.sin(t) * 5, 6, white);
      }
      line(c, const Offset(-6, 0), const Offset(7, 3), const Color(0xffc8bcab), 1);
    }
    if (kind == ProductKind.milk) {
      _paint.color = const Color(0xffc8e2e5);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-8, -9, 16, 20), const Radius.circular(3)), _paint);
      _paint.color = const Color(0xff4d91b5);
      c.drawRect(const Rect.fromLTWH(-5, -14, 10, 5), _paint);
      circle(c, 0, 2, 4, white);
    }
    if (kind == ProductKind.cage) {
      for (var i = 0; i < 4; i++) {
        line(c, Offset(-10 + i * 6, -12), Offset(-10 + i * 6, 10), cream, 2);
      }
    }
  }
}
