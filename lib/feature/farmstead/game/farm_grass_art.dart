import 'dart:math' as math;
import 'dart:ui';
import '../domain/farm_types.dart';

/// Rooted, tapered blades. Variation depends on the cell, never gameplay RNG.
class FarmGrassArt {
  final Paint _paint = Paint()..isAntiAlias = true;
  final Path _blade = Path();
  static const _greens = [Color(0xff397441), Color(0xff579346), Color(0xff80ae50)];

  void draw(Canvas canvas, GrassPatch patch, double time, {required bool reduceMotion}) {
    final position = patch.position;
    final age = patch.age;
    final drying = ((age - 24) / 6).clamp(0.0, 1.0);
    final fade = ((30 - age) / 1.5).clamp(0.0, 1.0);
    final wetness = (1 - age / 4).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(position.x, position.y);

    // Moist soil stays under the roots, gradually drying after watering.
    _paint.color = const Color(0xff65583c).withValues(alpha: .09 + .15 * wetness);
    canvas.drawOval(const Rect.fromLTWH(-17, -3, 34, 13), _paint);
    _paint.color = const Color(0xff304e30).withValues(alpha: .12 * fade);
    canvas.drawOval(const Rect.fromLTWH(-15, 0, 30, 9), _paint);

    // Rear rows first. Fewer, shorter blades represent the remaining feed.
    final count = patch.portions.clamp(0, 3) * 6;
    for (var i = 0; i < count; i++) {
      final seed = patch.cell * 37 + i * 17;
      final rootX = -13.0 + (seed % 27);
      final rootY = -1.0 + (i ~/ 6) * 3 + (seed % 5) * .35;
      final progress = reduceMotion ? 1.0 : ((age - (seed % 7) * .055) / .75).clamp(0.0, 1.0);
      final growth = progress * progress * (3 - 2 * progress);
      if (growth <= 0) continue;
      final height = (9.0 + seed % 10) * (.65 + patch.portions * .12) * growth;
      final wind = reduceMotion ? 0.0 : math.sin(time * 1.7 + patch.cell * .6 + i * .3) * 1.35;
      final lean = ((seed % 9) - 4) * .7 + wind;
      final tipX = rootX + lean * growth;
      final tipY = rootY - height;
      final width = (1.25 + seed % 3 * .3) * growth;
      final green = Color.lerp(_greens[seed % _greens.length], const Color(0xffb5a064), drying * .75)!;
      _paint.color = green.withValues(alpha: fade);
      _blade
        ..reset()
        ..moveTo(rootX - width, rootY)
        ..quadraticBezierTo(rootX - width + lean * .3, rootY - height * .65, tipX, tipY)
        ..quadraticBezierTo(rootX + width + lean * .6, rootY - height * .3, rootX + width, rootY)
        ..close();
      canvas.drawPath(_blade, _paint);

      // Narrow sunlit edge adds depth without gradients or blur layers.
      _paint
        ..color = const Color(0xffc3d980).withValues(alpha: .45 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .55;
      _blade
        ..reset()
        ..moveTo(rootX, rootY - .5)
        ..quadraticBezierTo(rootX + lean * .35, rootY - height * .5, tipX, tipY + .8);
      canvas.drawPath(_blade, _paint);
      _paint.style = PaintingStyle.fill;
    }
    canvas.restore();
  }
}
