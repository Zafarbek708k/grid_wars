import 'dart:ui';
import 'farm_art.dart';

/// A rigid cage with perspective depth, rear frame, steel bars and a latch.
class FarmCageArt {
  static void draw(Canvas c, {bool back = false, int bars = 5}) {
    const steel = Color(0xff80999d), light = Color(0xffe0eeea), shadow = Color(0xff354e52);
    if (back) {
      FarmArt.oval(c, const Rect.fromLTWH(-35, 21, 80, 13), const Color(0x440b3421));
      for (final x in [-23.0, 37.0]) {
        FarmArt.line(c, Offset(x, -62), Offset(x, 14), shadow, 4);
      }
      FarmArt.line(c, const Offset(-23, -62), const Offset(37, -62), steel, 4);
      FarmArt.line(c, const Offset(-23, 14), const Offset(37, 14), shadow, 5);
      return;
    }
    for (final y in [-51.0, 25.0]) {
      FarmArt.line(c, Offset(-33, y), Offset(27, y), shadow, 6);
      FarmArt.line(c, Offset(-33, y - 1), Offset(27, y - 1), light, 2);
      FarmArt.line(c, Offset(27, y), Offset(37, y - 11), steel, 4);
      FarmArt.line(c, Offset(-33, y), Offset(-23, y - 11), steel, 3);
    }
    for (var i = 0; i <= bars; i++) {
      final x = -33 + i * 12.0;
      FarmArt.line(c, Offset(x, -51), Offset(x, 25), shadow, 4);
      FarmArt.line(c, Offset(x - .7, -51), Offset(x - .7, 24), light, 1.5);
      FarmArt.line(c, Offset(x, -51), Offset(x + 10, -62), steel, 2);
    }
    FarmArt.line(c, const Offset(37, -62), const Offset(37, 14), steel, 3);
    FarmArt.line(c, const Offset(-33, 5), const Offset(27, 5), steel, 3);
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-7, 0, 12, 13), const Radius.circular(2)),
      Paint()..color = const Color(0xffe4b650),
    );
    FarmArt.circle(c, -1, 5, 1.6, shadow);
    FarmArt.line(c, const Offset(-1, 5), const Offset(-1, 9), shadow, 1.5);
  }
}
