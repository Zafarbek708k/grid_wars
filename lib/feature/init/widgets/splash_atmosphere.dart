import 'dart:math' as math;

import 'package:flutter/material.dart';

class SplashAtmosphere extends CustomPainter {
  SplashAtmosphere(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.15, -0.2),
          radius: 0.9,
          colors: [Color(0xFF173C50), Color(0xFF101D35), Color(0xFF080F1F)],
          stops: [0, 0.5, 1],
        ).createShader(bounds),
    );

    final glow = Rect.fromCenter(
      center: Offset(size.width * 0.75, size.height * 0.28),
      width: size.width * 1.2,
      height: size.width * 1.2,
    );
    canvas.drawOval(
      glow,
      Paint()..shader = const RadialGradient(colors: [Color(0x1949DCD7), Color(0x0049DCD7)]).createShader(glow),
    );

    final reveal = Curves.easeOut.transform(progress.value.clamp(0.0, 1.0));
    final spark = Paint();
    for (var i = 0; i < 34; i++) {
      final x = ((i * 73 + 19) % 101) / 101 * size.width;
      final y = ((i * 47 + 11) % 103) / 103 * size.height;
      final drift = math.sin(progress.value * math.pi + i) * 3;
      spark.color = (i.isEven ? const Color(0xFF91EDEB) : const Color(0xFFC7AEFF)).withValues(
        alpha: (0.10 + (i % 4) * 0.045) * reveal,
      );
      canvas.drawCircle(Offset(x, y + drift), i % 5 == 0 ? 1.5 : 0.8, spark);
    }

    final grid = Paint()
      ..color = const Color(0xFF7CDCE6).withValues(alpha: 0.055 * reveal)
      ..strokeWidth = 0.7;
    final horizon = size.height * 0.72;
    final vanishingPoint = Offset(size.width * 0.5, horizon);
    for (var i = -4; i <= 8; i++) {
      canvas.drawLine(vanishingPoint, Offset(size.width * i / 4, size.height), grid);
    }
    for (final fraction in [0.04, 0.14, 0.31, 0.57, 0.95]) {
      final y = horizon + (size.height - horizon) * fraction;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(SplashAtmosphere oldDelegate) => oldDelegate.progress != progress;
}
