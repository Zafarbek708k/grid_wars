import 'dart:math' as math;
import 'dart:ui';
import 'farm_art.dart';

class FarmScenery {
  static final Paint _p = Paint();
  static void background(Canvas c, double t) {
    _p.shader = Gradient.linear(Offset.zero, const Offset(0, 400), [const Color(0xffcceadb), const Color(0xff87bb65)]);
    c.drawRect(const Rect.fromLTWH(0, 0, 360, 400), _p);
    _p.shader = null;
    FarmArt.circle(c, 310, 25, 20, const Color(0xffffe19b));
    for (var i = 0; i < 4; i++) {
      final x = (i * 115 + t * 2) % 450 - 45;
      FarmArt.oval(c, Rect.fromLTWH(x, 20 + i % 2 * 15, 55, 13), const Color(0xb3ffffff));
    }
    _p.color = const Color(0xffb4cf8a);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5, 93, 350, 263), const Radius.circular(32)), _p);
    _p.color = const Color(0xff9ec573);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 102, 332, 245), const Radius.circular(24)), _p);
    // Small deterministic flowers and tufts, no random work per frame.
    for (var i = 0; i < 55; i++) {
      final x = 18.0 + (i * 53) % 324, y = 105.0 + (i * 71) % 233;
      FarmArt.line(c, Offset(x, y), Offset(x + 2, y - 4), const Color(0xff88b465), 1);
      if (i % 5 == 0) FarmArt.circle(c, x, y - 4, 1.8, i.isEven ? const Color(0xfff9e4b7) : const Color(0xffe9b6b0));
    }
    for (var i = 0; i < 16; i++) {
      final x = 9.0 + i * 23;
      FarmArt.line(c, Offset(x, 355), Offset(x, 375), const Color(0xffe9d7aa), 4);
    }
    FarmArt.line(c, const Offset(0, 360), const Offset(360, 360), const Color(0xffecdbb5), 3);
    FarmArt.line(c, const Offset(0, 370), const Offset(360, 370), const Color(0xffecdbb5), 3);
    _p.color = const Color(0xffe2c18d);
    c.drawRect(const Rect.fromLTWH(0, 383, 360, 17), _p);
  }

  static void buildings(
    Canvas c, {
    required double well,
    required double trip,
    required bool away,
    required double time,
    required double tripDuration,
    required bool reduceMotion,
  }) {
    // Well: blue pool, stone rim and red timber canopy.
    FarmArt.oval(c, const Rect.fromLTWH(23, 61, 63, 23), const Color(0xff799387));
    FarmArt.oval(c, const Rect.fromLTWH(27, 58, 55, 18), const Color(0xff5298ae));
    FarmArt.line(c, const Offset(30, 65), const Offset(30, 20), const Color(0xff906446), 5);
    FarmArt.line(c, const Offset(78, 65), const Offset(78, 20), const Color(0xff906446), 5);
    FarmArt.triangle(c, [const Offset(19, 27), const Offset(54, 6), const Offset(90, 27)], const Color(0xffb45c45));
    FarmArt.line(
      c,
      const Offset(54, 27),
      Offset(54, well > 0 ? 43 + math.sin(time * 8) * 6 : 57),
      const Color(0xfff5dba1),
      2,
    );
    if (well > 0) {
      _p
        ..color = const Color(0xffe7faff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      c.drawArc(const Rect.fromLTWH(40, 43, 28, 28), -math.pi / 2, math.pi * 2 * (1 - well / 3), false, _p);
      _p.style = PaintingStyle.fill;
    }
    // Barn: original cottage silhouette with timber doors.
    _p.color = const Color(0xffcc7354);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(140, 31, 81, 51), const Radius.circular(5)), _p);
    FarmArt.triangle(c, [const Offset(130, 35), const Offset(180, 2), const Offset(231, 35)], const Color(0xff814e45));
    _p.color = const Color(0xff774c3c);
    c.drawRect(const Rect.fromLTWH(166, 49, 29, 33), _p);
    FarmArt.line(c, const Offset(168, 52), const Offset(193, 79), const Color(0xffe2bb8b), 2);
    FarmArt.line(c, const Offset(193, 52), const Offset(168, 79), const Color(0xffe2bb8b), 2);
    FarmArt.circle(c, 180, 29, 7, const Color(0xffffdc9b));
    // Truck shifts slightly as it heads through the gate.
    c.save();
    final journey = away ? math.min(1.0, math.min(tripDuration - trip, trip)) : 0.0;
    c.translate(away ? (reduceMotion ? 100.0 : journey * 115) : 0, 0);
    _p.color = away ? const Color(0xff91a69b) : const Color(0xff438f9d);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(266, 43, 65, 26), const Radius.circular(5)), _p);
    _p.color = const Color(0xffe2c590);
    c.drawRect(const Rect.fromLTWH(265, 32, 39, 29), _p);
    _p.color = const Color(0xffcce7e4);
    c.drawRect(const Rect.fromLTWH(311, 46, 14, 10), _p);
    FarmArt.circle(c, 278, 70, 8, const Color(0xff3c514e));
    FarmArt.circle(c, 320, 70, 8, const Color(0xff3c514e));
    FarmArt.circle(c, 278, 70, 3, const Color(0xffc3d4ce));
    FarmArt.circle(c, 320, 70, 3, const Color(0xffc3d4ce));
    c.restore();
  }
}
