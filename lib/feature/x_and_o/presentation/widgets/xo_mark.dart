import 'package:flutter/material.dart';
import 'package:grid_wars/core/enums/game_item_type_enum.dart';

/// Rounded, extruded marks use the same coral/blue palette as the cover art.
class XOMark extends StatelessWidget {
  const XOMark({super.key, required this.item});
  final GameItemTypeEnum item;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _MarkPainter(item));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.item);
  final GameItemTypeEnum item;

  @override
  void paint(Canvas canvas, Size size) {
    if (item.isEmpty || size.isEmpty) return;
    final side = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100);
    final path = Path();
    if (item.isX) {
      path.moveTo(25, 24);
      path.lineTo(75, 74);
      path.moveTo(25, 74);
      path.lineTo(75, 24);
    } else {
      path.addOval(const Rect.fromLTWH(20, 19, 60, 60));
    }
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 19
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(0, 6);
    paint.color = const Color(0x30000000);
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(path, paint);
    paint.maskFilter = null;
    paint.color = item.isX ? const Color(0xFF9E3545) : const Color(0xFF2054A2);
    canvas.drawPath(path, paint);
    canvas.restore();
    paint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: item.isX
          ? const [Color(0xFFFFBA9F), Color(0xFFFA776F), Color(0xFFE44C59)]
          : const [Color(0xFFB1E9FF), Color(0xFF59AFF2), Color(0xFF3475D1)],
      stops: const [0, .45, 1],
    ).createShader(const Rect.fromLTWH(10, 10, 80, 80));
    canvas.drawPath(path, paint);
    paint.shader = null;
    paint.color = Colors.white.withValues(alpha: .45);
    paint.strokeWidth = 3;
    if (item.isX) {
      canvas.drawLine(const Offset(24, 20), const Offset(40, 36), paint);
      canvas.drawLine(const Offset(57, 36), const Offset(72, 21), paint);
    } else {
      canvas.drawArc(const Rect.fromLTWH(17, 16, 66, 66), 3.5, 1.5, false, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => oldDelegate.item != item;
}
