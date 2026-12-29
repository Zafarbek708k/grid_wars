import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// The shield and pulse launcher use the same local origin as the hero.
class GearPainter extends CustomPainter {
  const GearPainter({
    required this.left,
    required this.recoil,
    required this.armored,
    required this.armed,
    required this.lift,
  });
  final bool left, armored, armed;
  final double recoil, lift;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * (1 - lift));
    canvas.scale((left ? -1 : 1) * size.height / 50, size.height / 50);
    if (armored) {
      final bounds = Rect.fromCenter(center: const Offset(0, -24), width: 50, height: 56);
      canvas.drawOval(
        bounds,
        Paint()
          ..shader = ui.Gradient.radial(
            bounds.center,
            29,
            const [Color(0x000ADAFD), Color(0x000ADAFD), Color(0x7841E7FF)],
            const [0, .65, 1],
          ),
      );
      canvas.drawOval(
        bounds,
        Paint()
          ..color = const Color(0xff8afaff)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    if (armed) {
      canvas.translate(-recoil * 3, -19.5);
      void panel(double x, double y, double w, double h, Color color) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(1.6)),
          Paint()..color = color,
        );
      }

      panel(3, -2, 5, 9, const Color(0xff0c283b));
      panel(9, -3.5, 14, 7, const Color(0xff0e2941));
      panel(2, -5, 13, 10, const Color(0xff113153));
      panel(3, -4, 11, 6, const Color(0xff497cab));
      panel(4, -4, 9, 1.6, const Color(0xffb6e1eb));
      panel(6, -1, 6, 2, const Color(0xff7efff6));
      panel(16, -4, 4, 8, const Color(0xffffa92e));
      panel(21, -2, 2, 4, const Color(0xff62fffc));
      if (recoil > 0) {
        canvas.drawCircle(
          const Offset(24, 0),
          10 * recoil,
          Paint()
            ..shader = ui.Gradient.radial(const Offset(24, 0), 10 * recoil, const [Colors.white, Color(0x007dfdff)]),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GearPainter old) =>
      old.left != left || old.recoil != recoil || old.armed != armed || old.armored != armored || old.lift != lift;
}

class PulsePainter extends CustomPainter {
  const PulsePainter(this.sign);
  final double sign;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(sign, 1);
    canvas.drawCircle(
      Offset.zero,
      10,
      Paint()..shader = ui.Gradient.radial(Offset.zero, 10, const [Color(0xff36ffff), Color(0x0000b5ff)]),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTRB(-17, -2.5, 3, 2.5), const Radius.circular(2.5)),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(-17, 0), Offset.zero, const [Color(0x000077ff), Color(0xff60ffff)]),
    );
    canvas.drawCircle(Offset.zero, 3.3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(PulsePainter old) => old.sign != sign;
}
