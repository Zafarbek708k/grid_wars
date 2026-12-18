import 'farm_balance.dart';
import 'farm_types.dart';

/// Display snapshot shared by the loading panel and the truck artwork.
class FarmCargo {
  FarmCargo(Map<ProductKind, int> goods, Iterable<AnimalKind> animals)
    : goods = Map.unmodifiable(Map.fromEntries(goods.entries.where((e) => e.value > 0))),
      animals = List.unmodifiable(animals);

  factory FarmCargo.fromManifest(Map<String, dynamic> manifest) => FarmCargo({
    for (final e in (manifest['goods'] as Map).entries) ProductKind.values.byName(e.key as String): e.value as int,
  }, (manifest['animals'] as List).map((kind) => AnimalKind.values.byName(kind as String)));

  final Map<ProductKind, int> goods;
  final List<AnimalKind> animals;
  int get volume => goods.entries.fold(animals.length * 3, (n, e) => n + e.value * FarmBalance.volumes[e.key.index]);
  int get revenue =>
      goods.entries.fold(0, (n, e) => n + e.value * FarmBalance.prices[e.key.index]) +
      animals.fold(0, (n, kind) => n + FarmBalance.sellAnimal[kind.index]);
  bool get isEmpty => volume == 0;
}
