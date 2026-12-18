import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:grid_wars/feature/platformer/domain/entities/turtle_model.dart';

class TurtleWidget extends StatelessWidget {
  const TurtleWidget({
    super.key,
    required this.turtle,
    required this.animationTime,
  });

  final TurtleModel turtle;
  final double animationTime;

  @override
  Widget build(BuildContext context) {
    final bool facingLeft = turtle.direction < 0;
    final double step = math.sin(animationTime * 12) * 2;
    return Transform(
      alignment: Alignment.center,
      transform: facingLeft ? Matrix4.rotationY(math.pi) : Matrix4.identity(),
      child: CustomPaint(
        size: Size(turtle.width, turtle.height),
        painter: _TurtlePainter(step: step, defeated: turtle.defeated),
      ),
    );
  }
}

class _TurtlePainter extends CustomPainter {
  const _TurtlePainter({required this.step, required this.defeated});

  final double step;
  final bool defeated;

  @override
  void paint(Canvas canvas, Size size) {
    if (defeated) return;
    final double cx = size.width / 2;
    final Paint paint = Paint()..isAntiAlias = true;
    final Rect shadow = Rect.fromCenter(
      center: Offset(cx, size.height - 2),
      width: 34,
      height: 7,
    );
    paint.color = const Color(0x30000000);
    canvas.drawOval(shadow, paint);

    paint.shader = const LinearGradient(
      colors: [Color(0xff79cf63), Color(0xff2e7f47)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(7, 6, 29, 22));
    canvas.drawOval(const Rect.fromLTWH(7, 6, 29, 22), paint);
    paint.shader = null;
    paint.color = const Color(0xffb7e574);
    canvas.drawOval(const Rect.fromLTWH(13, 10, 18, 14), paint);
    paint.color = const Color(0xffd59646);
    canvas.drawOval(const Rect.fromLTWH(30, 10, 12, 14), paint);
    paint.color = const Color(0xfff5d08d);
    canvas.drawOval(const Rect.fromLTWH(35, 15, 7, 6), paint);
    paint.color = const Color(0xff203c2a);
    canvas.drawCircle(const Offset(36, 13), 1.4, paint);

    paint.color = const Color(0xff3b8e4b);
    for (final point in [
      Offset(10, 23 + step),
      Offset(20, 24 - step),
      Offset(29, 24 + step),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: point, width: 9, height: 6),
        paint,
      );
    }
    paint.color = const Color(0xfff0bd55);
    canvas.drawCircle(const Offset(20, 16), 2.2, paint);
    canvas.drawCircle(const Offset(27, 14), 2.2, paint);
    paint
      ..color = const Color(0xffffffff)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawArc(
      const Rect.fromLTWH(10, 8, 24, 20),
      math.pi,
      math.pi,
      false,
      paint,
    );
    paint.style = PaintingStyle.fill;
  }

  @override
  bool shouldRepaint(covariant _TurtlePainter oldDelegate) =>
      oldDelegate.step != step || oldDelegate.defeated != defeated;
}
