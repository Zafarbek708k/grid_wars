import 'dart:math' as math;
import 'dart:ui';
import '../domain/farm_engine.dart';

/// Shared positions and eligibility keep painted controls and taps in sync.
class FarmBuildingUpgrades {
  static const _centers = [Offset(92, 20), Offset(222, 20), Offset(338, 20)];

  static int? hit(FarmEngine engine, Offset point, double scale) {
    final radius = math.max(18.0, 22 / scale).clamp(18.0, 30.0);
    for (var i = 0; i < _centers.length; i++) {
      if (engine.canAffordUpgrade(i) && (point - _centers[i]).distance <= radius) return i;
    }
    return null;
  }

  static void draw(Canvas canvas, FarmEngine engine) {
    final paint = Paint();
    for (var i = 0; i < _centers.length; i++) {
      if (!engine.canAffordUpgrade(i)) continue;
      final center = _centers[i];
      canvas.drawCircle(center + const Offset(0, 3), 15, paint..color = const Color(0xff286244));
      canvas.drawCircle(center, 15, paint..color = const Color(0xfff7df87));
      canvas.drawCircle(center, 12.5, paint..color = const Color(0xff4e9963));
      paint
        ..color = const Color(0xfffff8df)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final arrow = Path()
        ..moveTo(center.dx - 5, center.dy - 1)
        ..lineTo(center.dx, center.dy - 6)
        ..lineTo(center.dx + 5, center.dy - 1)
        ..moveTo(center.dx, center.dy - 5)
        ..lineTo(center.dx, center.dy + 4)
        ..moveTo(center.dx - 5, center.dy + 7)
        ..lineTo(center.dx + 5, center.dy + 7);
      canvas.drawPath(arrow, paint);
      paint.style = PaintingStyle.fill;
    }
  }
}
