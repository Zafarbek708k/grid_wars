import 'package:flutter/material.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';

const puzzleTeal = Color(0xFF68D8C6);
const puzzleCream = Color(0xFFFFE9BE);
const puzzleInk = Color(0xFF175C53);

BoxDecoration puzzleSurface({double radius = 22, bool wood = false}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: wood
        ? const [Color(0xFFF6CE8E), Color(0xFFCC8647), Color(0xFF9A592E)]
        : const [Color(0xFF315C56), Color(0xFF1E3938), Color(0xFF192C2D)],
  ),
  border: Border.all(color: wood ? const Color(0xFFFFE0A7) : const Color(0xFF52786C)),
  boxShadow: [
    BoxShadow(color: wood ? const Color(0xFF6A381F) : const Color(0xFF0D1E1F), offset: const Offset(0, 5)),
    const BoxShadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 11)),
  ],
);

class Puzzle15Background extends StatelessWidget {
  const Puzzle15Background({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF325749), Color(0xFF1C3331), Color(0xFF14242A)],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _PuzzleBackdrop())),
          ),
        ),
        Positioned(
          right: -95,
          bottom: -40,
          child: IgnorePointer(
            child: Opacity(
              opacity: .07,
              child: Image.asset(
                'assets/images/game_cards/fifteenPuzzle.webp',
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

class Puzzle15Action extends StatelessWidget {
  const Puzzle15Action({super.key, required this.label, required this.icon, required this.onTap, this.primary = true});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => ArcadePressable(
    radius: 16,
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: puzzleSurface(wood: primary, radius: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: primary ? const Color(0xFF56351F) : puzzleCream, size: 21),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              style: TextStyle(
                color: primary ? const Color(0xFF56351F) : puzzleCream,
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

class Puzzle15Stat extends StatelessWidget {
  const Puzzle15Stat({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: puzzleSurface(radius: 16),
    child: Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFACC6B6), fontSize: 11, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 30,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(color: puzzleCream, fontSize: 25, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PuzzleBackdrop extends CustomPainter {
  const _PuzzleBackdrop();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x33E5BC71), Color(0x00E5BC71)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .1, 100), radius: size.width * .8));
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;
    for (var i = 0; i < 12; i++) {
      canvas.save();
      canvas.translate((i * 139.0 + 30) % size.width, (i * 173.0 + 70) % size.height);
      canvas.rotate(i.isEven ? -.2 : .2);
      final tile = RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 35, 35), const Radius.circular(9));
      paint.color = (i.isEven ? puzzleTeal : puzzleCream).withValues(alpha: .04);
      paint.style = PaintingStyle.fill;
      canvas.drawRRect(tile.shift(const Offset(0, 4)), paint);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1;
      paint.color = puzzleCream.withValues(alpha: .07);
      canvas.drawRRect(tile, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PuzzleBackdrop oldDelegate) => false;
}
