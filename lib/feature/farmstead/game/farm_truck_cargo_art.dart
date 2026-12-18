import 'dart:ui';
import '../domain/farm_cargo.dart';
import '../domain/farm_types.dart';
import 'farm_art.dart';
import 'farm_animal_sprites.dart';

class FarmTruckCargoArt {
  static void draw(Canvas canvas, FarmCargo cargo) {
    // Show each loaded type first, then repeat packages in remaining slots.
    // Exact quantities are listed in the loading panel; the bed stays readable.
    final items = <Object>[...cargo.goods.keys, ...cargo.animals.toSet()];
    for (final entry in cargo.goods.entries) {
      for (var n = 1; n < entry.value && items.length < 9; n++) {
        items.add(entry.key);
      }
    }
    for (var i = 0; i < items.length && i < 9; i++) {
      canvas.save();
      canvas.translate(267 + (i % 3) * 13.0, 29 + (i ~/ 3) * 10.0);
      final item = items[i];
      if (item is ProductKind) {
        canvas.scale(.36);
        FarmArt.product(canvas, item, 0);
      } else if (item is AnimalKind) {
        FarmAnimalSprites.instance.draw(canvas, item, reduceMotion: true, scale: .2);
      }
      canvas.restore();
    }
  }
}
