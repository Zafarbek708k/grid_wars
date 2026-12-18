import 'package:flutter/material.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';

const xoCream = Color(0xFFFFEDD3);
const xoLavender = Color(0xFFBFA0EE);
const xoRed = Color(0xFFFF786F);
const xoBlue = Color(0xFF65BDF8);

BoxDecoration xoSurface({bool light = false, double radius = 22, Color? accent}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: light
        ? const [Color(0xFFFFF3DE), Color(0xFFF5DAB7), Color(0xFFE4BF94)]
        : const [Color(0xFF57466F), Color(0xFF362B4A), Color(0xFF282139)],
  ),
  border: Border.all(
    color: accent ?? (light ? const Color(0xFFFFF8E8) : const Color(0xFF806B9A)),
    width: accent == null ? 1 : 1.7,
  ),
  boxShadow: [
    BoxShadow(color: light ? const Color(0xFF9B7799) : const Color(0xFF171122), offset: const Offset(0, 5)),
    const BoxShadow(color: Colors.black26, blurRadius: 18, offset: Offset(0, 10)),
  ],
);

class XOBackground extends StatelessWidget {
  const XOBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF49365E), Color(0xFF282036), Color(0xFF171A2B)],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _XOBackdrop())),
          ),
        ),
        Positioned(
          right: -100,
          bottom: -45,
          child: IgnorePointer(
            child: Opacity(
              opacity: .075,
              child: Image.asset(
                'assets/images/game_cards/ticTacToe.webp',
                width: 440,
                height: 440,
                cacheWidth: 640,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

class XOAction extends StatelessWidget {
  const XOAction({super.key, required this.label, required this.icon, required this.onTap, this.primary = true});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => ArcadePressable(
    onTap: onTap,
    radius: 16,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: xoSurface(light: primary, radius: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: primary ? const Color(0xFF624164) : xoCream, size: 21),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              style: TextStyle(
                color: primary ? const Color(0xFF624164) : xoCream,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _XOBackdrop extends CustomPainter {
  const _XOBackdrop();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x44789EE1), Color(0x00789EE1)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .1, 120), radius: size.width * .8));
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;
    paint.strokeWidth = 5;
    paint.strokeCap = StrokeCap.round;
    paint.style = PaintingStyle.stroke;
    for (var i = 0; i < 12; i++) {
      final center = Offset((i * 137.0 + 20) % size.width, (i * 173.0 + 50) % size.height);
      paint.color = (i.isEven ? xoRed : xoBlue).withValues(alpha: .07);
      if (i.isEven) {
        canvas.drawLine(center - const Offset(10, 10), center + const Offset(10, 10), paint);
        canvas.drawLine(center + const Offset(-10, 10), center + const Offset(10, -10), paint);
      } else {
        canvas.drawCircle(center, 14, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _XOBackdrop oldDelegate) => false;
}
