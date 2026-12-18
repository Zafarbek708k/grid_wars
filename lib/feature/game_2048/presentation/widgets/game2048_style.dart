import 'package:flutter/material.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';

const game2048Gold = Color(0xFFFFC968);
const game2048Ink = Color(0xFF643716);

BoxDecoration game2048Surface({double radius = 22, bool light = false}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: light
        ? const [Color(0xFFFFE7B0), Color(0xFFFFC66D), Color(0xFFEDA24D)]
        : const [Color(0xFF644536), Color(0xFF382A28), Color(0xFF281E20)],
  ),
  border: Border.all(color: light ? const Color(0xFFFFEBC7) : const Color(0xFF94705A)),
  boxShadow: [
    BoxShadow(color: light ? const Color(0xFF9B551F) : const Color(0xFF150F16), offset: const Offset(0, 5)),
    const BoxShadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 12)),
  ],
);

class Game2048Background extends StatelessWidget {
  const Game2048Background({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF493029), Color(0xFF241D27), Color(0xFF161722)],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _BackdropPainter())),
          ),
        ),
        Positioned(
          right: -90,
          bottom: -40,
          child: IgnorePointer(
            child: Opacity(
              opacity: .07,
              child: Image.asset(
                'assets/images/game_cards/game2048.webp',
                width: 420,
                height: 420,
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

class Game2048Action extends StatelessWidget {
  const Game2048Action({super.key, required this.label, required this.icon, required this.onTap, this.primary = true});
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: game2048Surface(radius: 16, light: primary),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: primary ? game2048Ink : game2048Gold, size: 21),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              style: TextStyle(
                color: primary ? game2048Ink : const Color(0xFFFFE9C8),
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

class Game2048Stat extends StatelessWidget {
  const Game2048Stat({super.key, required this.label, required this.value, this.best = false});
  final String label;
  final int value;
  final bool best;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: game2048Surface(radius: 16, light: best),
    child: Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: best ? game2048Ink : const Color(0xFFD2B79D),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 31,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value',
              style: TextStyle(
                color: best ? game2048Ink : const Color(0xFFFFF1DC),
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    paint.shader = const RadialGradient(
      colors: [Color(0x28FFC161), Color(0x00FFC161)],
    ).createShader(Rect.fromCircle(center: Offset(size.width * .2, 100), radius: size.width * .8));
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;
    for (var i = 0; i < 12; i++) {
      final x = (i * 137.0 + 23) % size.width;
      final y = (i * 181.0 + 40) % size.height;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i.isEven ? .22 : -.22);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 28 + i % 3 * 12, height: 28 + i % 3 * 12),
        const Radius.circular(8),
      );
      paint.color = const Color(0x08FFC968);
      paint.style = PaintingStyle.fill;
      canvas.drawRRect(rect.shift(const Offset(0, 4)), paint);
      paint.color = const Color(0x14FFC968);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1;
      canvas.drawRRect(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => false;
}
