import 'package:flutter/material.dart';
import '../domain/farm_types.dart';
import '../game/farm_animal_sprites.dart';

class FarmAnimalPortrait extends StatelessWidget {
  const FarmAnimalPortrait({super.key, required this.kind, this.size = 56});
  final AnimalKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _AnimalPainter(kind)),
  );
}

class _AnimalPainter extends CustomPainter {
  const _AnimalPainter(this.kind);
  final AnimalKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.73);
    canvas.scale(size.width / 70);
    FarmAnimalSprites.instance.draw(canvas, kind, scale: 0.9);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AnimalPainter oldDelegate) => oldDelegate.kind != kind;
}
