import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Static scenery lives in a separate repaint boundary from the moving actors.
class PlatformerIntroScenery extends CustomPainter {
  const PlatformerIntroScenery();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 440, size.height / 360);
    final paint = Paint()..isAntiAlias = true;
    final sky = Rect.fromCircle(center: const Offset(220, 166), radius: 166);
    paint.shader = const RadialGradient(
      colors: [Color(0x6654C5AF), Color(0x22258591), Color(0x00258591)],
    ).createShader(sky);
    canvas.drawOval(sky, paint);
    paint.shader = null;

    // Warm sun with soft rays behind the collectible star.
    const sun = Offset(344, 65);
    paint.shader = const RadialGradient(
      colors: [Color(0x44FFE395), Color(0x00FFE395)],
    ).createShader(Rect.fromCircle(center: sun, radius: 59));
    canvas.drawCircle(sun, 59, paint);
    paint.shader = const LinearGradient(
      colors: [Color(0xFFFFEAB0), Color(0xFFF5B84D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromCircle(center: sun, radius: 20));
    canvas.drawCircle(sun, 20, paint);
    paint.shader = null;
    paint.color = const Color(0x66FFDF8A);
    paint.strokeWidth = 2;
    paint.strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(sun + direction * 28, sun + direction * 34, paint);
    }

    _cloud(canvas, const Offset(58, 67), 1, .6);
    _cloud(canvas, const Offset(313, 133), .8, .3);
    _cloud(canvas, const Offset(20, 175), .6, .2);

    // Distant soft hills frame the floating island without covering it.
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x444ABF9C), Color(0x00218188)],
    ).createShader(const Rect.fromLTWH(0, 150, 440, 170));
    final hills = Path()
      ..moveTo(0, 280)
      ..cubicTo(20, 210, 50, 175, 85, 230)
      ..cubicTo(120, 150, 135, 195, 171, 245)
      ..cubicTo(215, 210, 243, 235, 270, 256)
      ..cubicTo(320, 146, 340, 163, 385, 245)
      ..quadraticBezierTo(420, 210, 440, 265)
      ..lineTo(440, 330)
      ..lineTo(0, 330)
      ..close();
    canvas.drawPath(hills, paint);
    paint.shader = null;

    paint.color = const Color(0x30000000);
    canvas.drawOval(const Rect.fromLTWH(106, 321, 232, 16), paint);
    paint.color = const Color(0x125CDAB8);
    canvas.drawOval(const Rect.fromLTWH(87, 317, 270, 24), paint);
    canvas.restore();
  }

  void _cloud(Canvas canvas, Offset at, double scale, double opacity) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final bounds = const Rect.fromLTWH(0, 0, 90, 40);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: opacity),
          Color(0xFFB6DDE0).withValues(alpha: opacity * .5),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds);
    final path = Path()
      ..moveTo(12, 39)
      ..cubicTo(-6, 39, -3, 17, 14, 18)
      ..cubicTo(13, -1, 42, -6, 48, 12)
      ..cubicTo(60, 2, 76, 13, 74, 24)
      ..cubicTo(94, 22, 98, 39, 78, 39)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PlatformerIntroScenery oldDelegate) => false;
}
