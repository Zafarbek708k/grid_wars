import 'dart:math' as math;
import 'dart:ui';
import '../domain/farm_engine.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_cargo.dart';
import 'farm_art.dart';
import 'farm_truck_cargo_art.dart';

/// Dimensional timber, stone and metal scenery. Animation follows simulation time.
class FarmBuildings {
  static const wood = Color(0xff79513c), cream = Color(0xffffe9b8), dark = Color(0xff344c47);
  static void box(Canvas c, Rect r, Color color, {double radius = 3}) {
    c.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(radius)),
      Paint()
        ..shader = Gradient.linear(
          r.topLeft,
          r.bottomRight,
          [Color.lerp(color, const Color(0xffffffff), .2)!, color, Color.lerp(color, const Color(0xff000000), .25)!],
          const [0.0, 0.5, 1.0],
        ),
    );
  }

  static void draw(Canvas c, FarmEngine e, double time, {required bool reduceMotion}) {
    _well(c, e, reduceMotion ? 0 : time);
    _barn(c, e);
    truck(c, e, reduceMotion: reduceMotion);
  }

  static void _well(Canvas c, FarmEngine e, double time) {
    final tier = e.wellTier;
    FarmArt.oval(c, const Rect.fromLTWH(15, 67, 82, 12), const Color(0x330a3521));
    if (tier > 0) {
      box(c, const Rect.fromLTWH(80, 35, 17, 36), const Color(0xff75aeba));
      FarmArt.oval(c, const Rect.fromLTWH(80, 31, 17, 9), cream);
      FarmArt.line(c, const Offset(80, 54), const Offset(74, 54), dark, 3);
    }
    box(c, const Rect.fromLTWH(25, 51, 49, 24), const Color(0xffa7aaa0));
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 4; col++) {
        box(
          c,
          Rect.fromLTWH(27 + col * 11.0 + (row.isOdd ? 3 : 0), 53 + row * 7.0, 9, 5),
          row.isEven ? const Color(0xffc7c9b9) : const Color(0xff929b95),
          radius: 1,
        );
      }
    }
    FarmArt.oval(c, const Rect.fromLTWH(24, 44, 51, 18), cream);
    FarmArt.oval(c, const Rect.fromLTWH(29, 47, 41, 12), const Color(0xff294f5d));
    FarmArt.oval(
      c,
      const Rect.fromLTWH(32, 50, 35, 7),
      e.water == 0 ? const Color(0xff426268) : const Color(0xff5bc9e0),
    );
    for (final x in [23.0, 74.0]) {
      box(c, Rect.fromLTWH(x, 17, 5, 51), wood);
      FarmArt.line(c, Offset(x + 1, 20), Offset(x + 1, 64), cream, .8);
    }
    FarmArt.line(c, const Offset(25, 28), const Offset(78, 28), dark, 5);
    final active = e.refillLeft > 0;
    final progress = active ? 1 - e.refillLeft / 3 : 1.0;
    final bucketY = active ? 49 - math.sin(progress * math.pi) * 17 : 48.0;
    FarmArt.line(c, const Offset(51, 27), Offset(51, bucketY), cream, 1.5);
    box(c, Rect.fromLTWH(45, bucketY, 13, 11), const Color(0xff9bb4bc));
    FarmArt.oval(c, Rect.fromLTWH(45, bucketY - 2, 13, 5), const Color(0xffd4e9e4));
    if (active && progress > .45) {
      FarmArt.line(c, Offset(53, bucketY + 7), const Offset(63, 53), const Color(0xff9aeeff), 2);
      for (var i = 0; i < 4; i++) {
        final phase = (time * 2 + i / 4) % 1;
        FarmArt.circle(
          c,
          61 + math.sin(i * 2) * phase * 8,
          53 - math.sin(phase * math.pi) * 8,
          1.2,
          const Color(0xffb8f5ff),
        );
      }
    }
    final angle = active ? time * 6 : 0.0;
    FarmArt.circle(c, 80, 29, 5, dark);
    FarmArt.line(c, const Offset(80, 29), Offset(80 + math.cos(angle) * 9, 29 + math.sin(angle) * 9), cream, 2);
    final roof = [const Color(0xffb96246), const Color(0xff458e84), const Color(0xff397eaa)][tier];
    FarmArt.triangle(c, [const Offset(14, 23), const Offset(50, 3), const Offset(87, 23)], roof);
    FarmArt.line(c, const Offset(14, 23), const Offset(50, 3), cream, 2);
    if (tier == 2) {
      box(c, const Rect.fromLTWH(83, 22, 9, 10), const Color(0xffdcb653));
      FarmArt.line(c, const Offset(87, 22), const Offset(87, 14), dark, 2);
    }
    _tier(c, 49, 12, tier);
  }

  static void _barn(Canvas c, FarmEngine e) {
    final tier = e.warehouseTier;
    FarmArt.oval(c, const Rect.fromLTWH(127, 70, 108, 12), const Color(0x330a3521));
    if (tier > 0) {
      box(c, const Rect.fromLTWH(211, 34, 22, 40), const Color(0xffabc3bb));
      FarmArt.oval(c, const Rect.fromLTWH(211, 29, 22, 12), const Color(0xffe1d5b3));
      FarmArt.line(c, const Offset(212, 51), const Offset(231, 51), dark, 1);
    }
    box(c, const Rect.fromLTWH(140, 29, 70, 47), const Color(0xffb96445));
    box(c, const Rect.fromLTWH(203, 31, 13, 45), const Color(0xff854933));
    for (var y = 36.0; y < 76; y += 7) {
      FarmArt.line(c, Offset(142, y), Offset(202, y), const Color(0xffe49a6f), 1);
    }
    FarmArt.triangle(c, [const Offset(131, 33), const Offset(174, 3), const Offset(217, 33)], const Color(0xff555b57));
    FarmArt.triangle(c, [const Offset(174, 3), const Offset(217, 33), const Offset(230, 33)], const Color(0xff344746));
    FarmArt.line(c, const Offset(131, 33), const Offset(174, 3), cream, 2);
    box(c, const Rect.fromLTWH(159, 45, 31, 31), wood);
    FarmArt.line(c, const Offset(174, 46), const Offset(174, 74), cream, 2);
    FarmArt.line(c, const Offset(160, 47), const Offset(188, 73), cream, 2);
    FarmArt.line(c, const Offset(188, 47), const Offset(160, 73), cream, 2);
    FarmArt.circle(c, 174, 27, 6, cream);
    FarmArt.circle(c, 174, 27, 4, const Color(0xff446a75));
    if (tier == 2) {
      box(c, const Rect.fromLTWH(125, 43, 14, 32), const Color(0xffa56547));
      box(c, const Rect.fromLTWH(124, 40, 17, 5), dark);
      FarmArt.line(c, const Offset(131, 45), const Offset(131, 71), cream, 1);
    }
    for (var i = 0; i < math.min(3, (e.used / 5).ceil()); i++) {
      box(c, Rect.fromLTWH(194 + i % 2 * 12.0, 65 - i ~/ 2 * 11.0, 11, 10), const Color(0xffd6ae68));
    }
    _tier(c, 174, 13, tier);
  }

  static void truck(Canvas c, FarmEngine e, {bool reduceMotion = true, FarmCargo? cargo, bool parked = false}) {
    final duration = (e.manifest?['duration'] as num?)?.toDouble() ?? FarmBalance.tripSeconds[e.truckTier];
    // Brief loading dwell before departure, then return empty after the sale.
    final travel = e.manifest == null ? 0.0 : math.min(duration - e.tripLeft - .65, e.tripLeft).clamp(0.0, 1.0);
    c.save();
    c.clipRect(const Rect.fromLTWH(242, 0, 118, 80));
    c.translate(parked || e.manifest == null ? 0 : (reduceMotion ? 120 : travel * 120), 0);
    FarmArt.oval(c, const Rect.fromLTWH(252, 70, 92, 10), const Color(0x330a3521));
    box(c, const Rect.fromLTWH(256, 55, 84, 13), dark);
    box(c, const Rect.fromLTWH(257, 30, 47, 29), const Color(0xffc19a5e));
    for (var y = 34.0; y < 58; y += 7) {
      FarmArt.line(c, Offset(260, y), Offset(300, y), cream, 1);
    }
    for (final x in [260.0, 299.0]) {
      FarmArt.line(c, Offset(x, 31), Offset(x, 59), wood, 2);
    }
    if (e.truckTier > 0) box(c, const Rect.fromLTWH(255, 26, 51, 8), const Color(0xff5a867a));
    if (e.truckTier == 2) box(c, const Rect.fromLTWH(254, 21, 53, 7), const Color(0xffe3be6e));
    final load = cargo ?? (e.manifest == null || e.tripLeft <= 1 ? null : FarmCargo.fromManifest(e.manifest!));
    if (load != null && !load.isEmpty) {
      FarmTruckCargoArt.draw(c, load);
      box(c, const Rect.fromLTWH(257, 53, 47, 6), wood);
    }
    box(c, const Rect.fromLTWH(306, 38, 30, 27), const Color(0xff4a9caa));
    box(c, const Rect.fromLTWH(311, 40, 20, 12), const Color(0xffbfe9ee));
    FarmArt.line(c, const Offset(313, 41), const Offset(319, 50), const Color(0xfff2ffff), 2);
    box(c, const Rect.fromLTWH(332, 57, 7, 5), const Color(0xffffdfa3));
    for (final x in [269.0, 324.0]) {
      FarmArt.circle(c, x, 67, 9, const Color(0xff273638));
      FarmArt.circle(c, x, 67, 5, const Color(0xffa9bdba));
      final angle = reduceMotion ? 0 : travel * 12;
      FarmArt.line(c, Offset(x, 67), Offset(x + math.cos(angle) * 4, 67 + math.sin(angle) * 4), cream, 1);
    }
    _tier(c, 280, 59, e.truckTier);
    c.restore();
  }

  static void _tier(Canvas c, double x, double y, int tier) {
    for (var i = 0; i <= tier; i++) {
      FarmArt.circle(c, x + (i - tier / 2) * 6, y, 2, const Color(0xffffd477));
    }
  }
}
