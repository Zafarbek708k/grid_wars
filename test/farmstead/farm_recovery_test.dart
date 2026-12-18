import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_engine.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_levels.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_types.dart';

FarmEngine emptyFarm() => FarmEngine(const FarmLevel(12, 0, [0, 0, 0, 0, 0], [FarmGoal('earn', 9000)], 260, 380));

void main() {
  test('a sellable helper keeps a depleted farm recoverable', () {
    final e = emptyFarm()..spawnAnimal(AnimalKind.cat);
    e.tick(1 / 30);
    expect(e.status, FarmStatus.playing);
    expect(e.dispatch({}, [e.animals.first.id]), isTrue);
    e.tick(12);
    expect(e.coins, 125);
    expect(e.buy(AnimalKind.duck), isTrue);
  });

  test('a bear can still be caught and sold to restart production', () {
    final e = emptyFarm()..spawnAnimal(AnimalKind.bear);
    e.tick(1 / 30);
    expect(e.status, FarmStatus.playing);
    for (var i = 0; i < 6; i++) {
      e.cageBear(e.animals.first.id);
    }
    expect(e.inventory[ProductKind.cage], 1);
    expect(e.dispatch({ProductKind.cage: 1}, []), isTrue);
    e.tick(12);
    expect(e.coins, 150);
    expect(e.buy(AnimalKind.duck), isTrue);
  });

  test('an empty farm with no remaining resources ends safely', () {
    final e = emptyFarm();
    e.tick(1 / 30);
    expect(e.status, FarmStatus.failed);
  });

  test('a distant dog must reach a bear before it protects animals', () {
    final e = emptyFarm();
    for (final kind in [AnimalKind.duck, AnimalKind.dog, AnimalKind.bear]) {
      e.spawnAnimal(kind);
    }
    final duck = e.animals[0], dog = e.animals[1], bear = e.animals[2];
    duck.position = FarmPoint(120, 180);
    duck.destination = FarmPoint(120, 180);
    bear.position = FarmPoint(120, 180);
    dog.position = FarmPoint(330, 320);
    e.tick(1 / 30);
    expect(e.animals.contains(duck), isFalse);
    expect(e.animals.contains(dog), isTrue);
  });

  test('cat carrying cargo survives a save and cannot be sold mid-delivery', () {
    final e = emptyFarm()..coins = 500;
    e.spawnAnimal(AnimalKind.cat);
    final cat = e.animals.last..carrying = ProductKind.milk;
    final restored = restoreFarm(e.toJson());
    expect(restored.reserved, 3);
    restored.resume();
    expect(restored.dispatch({}, [cat.id]), isFalse);
    expect(restored.animals.last.carrying, ProductKind.milk);
  });
}
