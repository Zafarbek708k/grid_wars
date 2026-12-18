import 'package:flutter/material.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_types.dart';
import '../game/farm_art.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmProductLoadCard extends StatelessWidget {
  const FarmProductLoadCard({
    super.key,
    required this.kind,
    required this.stock,
    required this.count,
    required this.maximum,
    required this.onChanged,
  });
  final ProductKind kind;
  final int stock, count, maximum;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: count > 0 ? const Color(0xffe2efdc) : Colors.white70,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: count > 0 ? farmGreen : const Color(0xffdedcc8)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            SizedBox(width: 44, height: 44, child: CustomPaint(painter: _ProductPainter(kind))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${productName(kind)} · $stock',
                    style: const TextStyle(color: farmInk, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text('${FarmBalance.prices[kind.index]} 🪙', style: const TextStyle(color: farmGreen)),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              farmText('volume', args: {'n': '${FarmBalance.volumes[kind.index]}'}),
              style: const TextStyle(color: farmGreen, fontSize: 12),
            ),
            IconButton(
              tooltip: farmText('unloadProduct'),
              onPressed: count > 0 ? () => onChanged(count - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '$count',
              style: const TextStyle(color: farmInk, fontSize: 19, fontWeight: FontWeight.w900),
            ),
            IconButton(
              tooltip: farmText('loadProduct'),
              onPressed: count < maximum ? () => onChanged(count + 1) : null,
              icon: const Icon(Icons.add_circle_rounded),
            ),
            TextButton(onPressed: count < maximum ? () => onChanged(maximum) : null, child: Text(farmText('loadMax'))),
          ],
        ),
      ],
    ),
  );
}

class _ProductPainter extends CustomPainter {
  _ProductPainter(this.kind);
  final ProductKind kind;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    FarmArt.product(canvas, kind, 0);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProductPainter oldDelegate) => oldDelegate.kind != kind;
}
