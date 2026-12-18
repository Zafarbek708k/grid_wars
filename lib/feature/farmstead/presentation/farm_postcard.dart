import 'package:flutter/material.dart';
import '../domain/farm_types.dart';
import '../game/farm_art.dart';
import '../game/farm_scenery.dart';
import '../game/farm_buildings.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_levels.dart';
import '../game/farm_animal_sprites.dart';

/// Reuses the actual farm artwork in the menu instead of loading a large image.
class FarmPostcard extends StatelessWidget {
  const FarmPostcard({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        width: 340,
        height: 145,
        child: FutureBuilder<void>(
          future: FarmAnimalSprites.instance.load(),
          builder: (_, snapshot) =>
              CustomPaint(painter: _FarmPostcardPainter(loaded: snapshot.connectionState == ConnectionState.done)),
        ),
      ),
    ),
  );
}

class _FarmPostcardPainter extends CustomPainter {
  _FarmPostcardPainter({required this.loaded});
  final bool loaded;
  static final _preview = FarmEngine(FarmLevel.byId(1));
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 185);
    FarmScenery.background(canvas, 0);
    FarmBuildings.draw(canvas, _preview, 0, reduceMotion: true);
    final kinds = [AnimalKind.duck, AnimalKind.sheep, AnimalKind.cow, AnimalKind.cat, AnimalKind.dog];
    for (var i = 0; i < kinds.length; i++) {
      FarmArt.animal(canvas, FarmAnimal(i, kinds[i], FarmPoint(35 + 70.0 * i, 133 + (i.isEven ? 0 : 10))), 0);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FarmPostcardPainter oldDelegate) => oldDelegate.loaded != loaded;
}
