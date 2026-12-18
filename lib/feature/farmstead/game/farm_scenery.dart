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
}
