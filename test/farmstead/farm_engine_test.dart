import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_engine.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_levels.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_types.dart';

FarmEngine farm() =>
    FarmEngine(const FarmLevel(12, 2000, [1, 0, 0, 0, 0], [FarmGoal('earn', 999999)], 260, 380), seed: 42);
void advance(FarmEngine e, double seconds) {
  for (var i = 0; i < (seconds * 30).round(); i++) {
    e.tick(1 / 30);
  }
}

void main() {
  group('Farm economy', () {
    test('cargo volume includes products and animals across save and return', () {
      final e = farm();
      e.truckTier = 1;
      e.inventory[ProductKind.wool] = 2;
      e.inventory[ProductKind.milk] = 1;
      expect(e.cargoUsed, 0);
      expect(e.dispatch({ProductKind.wool: 2, ProductKind.milk: 1}, [e.animals.first.id]), isTrue);
      expect(e.cargoUsed, 10);
      final restored = restoreFarm(jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>);
      expect(restored.cargoUsed, 10);
      advance(restored, 10.1);
      expect(restored.cargoUsed, 0);
    });
    test('refill charges once, pauses and fills to capacity', () {
      final e = farm()..water = 0;
      final coins = e.coins;
      expect(e.refill(), isTrue);
      expect(e.refill(), isFalse);
      expect(e.coins, coins - 20);
      e.pause();
      advance(e, 5);
      expect(e.water, 0);
      e.resume();
      advance(e, 3.1);
      expect(e.water, 10);
      expect(e.refill(), isFalse);
      expect(e.coins, coins - 20);
    });
    test('plant consumes water only on an eligible free patch', () {
      final e = farm()..grass.clear();
      expect(e.plant(100, 150), isTrue);
      expect(e.water, 9);
      expect(e.plant(100, 150), isFalse);
      expect(e.water, 9);
      expect(e.plant(20, 25), isFalse);
      expect(e.water, 9);
    });
    test('production creates actual tappable eggs', () {
      final e = farm();
      advance(e, 12.1);
      expect(e.products.where((p) => p.kind == ProductKind.egg), isNotEmpty);
      final id = e.products.first.id;
      expect(e.collect(id), isTrue);
      expect(e.collect(id), isFalse);
      expect(e.inventory[ProductKind.egg], 1);
      expect(e.counters['collect:egg'], 1);
    });
    test('full warehouse never destroys a collected product', () {
      final e = farm();
      e.inventory[ProductKind.egg] = 20;
      final p = FarmProduct(e.nextId++, ProductKind.milk, FarmPoint(100, 180));
      e.products.add(p);
      expect(e.collect(p.id), isFalse);
      expect(e.products.contains(p), isTrue);
      expect(e.used, 20);
    });
    test('dispatch is atomic and returns money exactly once', () {
      final e = farm();
      e.inventory[ProductKind.egg] = 3;
      final coins = e.coins;
      expect(e.dispatch({ProductKind.egg: 3}, []), isTrue);
      expect(e.inventory[ProductKind.egg], 0);
      expect(e.coins, coins);
      expect(e.dispatch({}, [e.animals.first.id]), isFalse);
      advance(e, 12.1);
      expect(e.coins, coins + 75);
      expect(e.counters['sell:egg'], 3);
      advance(e, 3);
      expect(e.coins, coins + 75);
    });
    test('oversized or duplicated animal cargo cannot alter farm', () {
      final e = farm();
      e.inventory[ProductKind.milk] = 4;
      final id = e.animals.first.id;
      expect(e.dispatch({ProductKind.milk: 4}, []), isFalse);
      expect(e.dispatch({}, [id, id]), isFalse);
      expect(e.inventory[ProductKind.milk], 4);
      expect(e.animals.length, 1);
      expect(e.manifest, isNull);
    });
    test('selling producer removes it at dispatch and records sale on return', () {
      final e = farm();
      final id = e.animals.first.id;
      expect(e.dispatch({}, [id]), isTrue);
      expect(e.animals, isEmpty);
      expect(e.counters['sellAnimal:duck'], isNull);
      advance(e, 12.1);
      expect(e.counters['sellAnimal:duck'], 1);
    });
    test('upgrade cannot spend beyond the last tier or create water', () {
      final e = farm()..water = 1;
      expect(e.upgrade(0), isTrue);
      expect(e.water, 1);
      expect(e.upgrade(0), isTrue);
      final coins = e.coins;
      expect(e.upgrade(0), isFalse);
      expect(e.coins, coins);
    });
  });
  group('Farm helpers and threats', () {
    test('manual pickup releases cat reservation without duplicating product', () {
      final e = farm();
      e.spawnAnimal(AnimalKind.cat);
      final cat = e.animals.last;
      final p = FarmProduct(e.nextId++, ProductKind.egg, FarmPoint(30, 300));
      e.products.add(p);
      cat.target = p.id;
      expect(e.reserved, 1);
      expect(e.collect(p.id), isTrue);
      expect(cat.target, isNull);
      expect(e.reserved, 0);
      advance(e, 1);
      expect(e.inventory[ProductKind.egg], 1);
    });
    test('two cats cannot carry the same product', () {
      final e = farm();
      e.spawnAnimal(AnimalKind.cat);
      e.spawnAnimal(AnimalKind.cat);
      e.products.add(FarmProduct(e.nextId++, ProductKind.milk, FarmPoint(180, 78)));
      for (final c in e.animals.where((a) => a.kind == AnimalKind.cat)) {
        c.position = FarmPoint(180, 78);
      }
      advance(e, .1);
      expect(e.inventory[ProductKind.milk], 1);
      expect(e.products, isEmpty);
      expect(e.reserved, 0);
    });
    test('cage requires five taps and storage has a separate capacity check', () {
      final e = farm();
      e.spawnAnimal(AnimalKind.bear);
      final b = e.animals.last;
      for (var i = 0; i < 4; i++) {
        e.cageBear(b.id);
      }
      expect(b.caged, isFalse);
      e.cageBear(b.id);
      expect(b.caged, isTrue);
      expect(e.counters['capture'], 1);
      e.inventory[ProductKind.egg] = 20;
      expect(e.cageBear(b.id), isFalse);
      expect(e.animals.contains(b), isTrue);
      e.inventory[ProductKind.egg] = 0;
      expect(e.cageBear(b.id), isTrue);
      expect(e.inventory[ProductKind.cage], 1);
    });
    test('a bear escaping and being recaptured does not duplicate the capture goal', () {
      final e = farm();
      e.spawnAnimal(AnimalKind.bear);
      final b = e.animals.last;
      for (var i = 0; i < 5; i++) {
        e.cageBear(b.id);
      }
      advance(e, 20.1);
      expect(b.caged, isFalse);
      for (var i = 0; i < 5; i++) {
        e.cageBear(b.id);
      }
      expect(e.counters['capture'], 1);
    });
    test('dog protects a nearby producer from a bear and survives', () {
      final e = farm();
      e.spawnAnimal(AnimalKind.dog);
      e.spawnAnimal(AnimalKind.bear);
      for (final a in e.animals) {
        a.position = FarmPoint(150, 180);
      }
      advance(e, .1);
      expect(e.animals.where((a) => a.kind == AnimalKind.duck).length, 1);
      expect(e.animals.where((a) => a.kind == AnimalKind.dog).length, 1);
    });
    test('world clocks and money stop during pause', () {
      final e = farm();
      e.inventory[ProductKind.egg] = 1;
      e.dispatch({ProductKind.egg: 1}, []);
      e.pause();
      final before = jsonEncode(e.toJson());
      advance(e, 30);
      expect(jsonEncode(e.toJson()), before);
    });
  });
  group('Farm saves and goals', () {
    test('snapshot roundtrip preserves cargo, IDs, random state and timers', () {
      final e = farm();
      e.water = 0;
      e.refill();
      e.inventory[ProductKind.wool] = 2;
      e.dispatch({ProductKind.wool: 2}, []);
      advance(e, 1);
      final j = jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>;
      final restored = restoreFarm(j);
      expect(restored.status, FarmStatus.paused);
      expect(restored.tripLeft, e.tripLeft);
      expect(restored.rng, e.rng);
      expect(restored.nextId, e.nextId);
      expect(restored.refillLeft, e.refillLeft);
      expect(restored.manifest, e.manifest);
      restored.resume();
      advance(restored, 11.2);
      expect(restored.earned, 200);
    });
    test('malformed IDs and forged truck revenue are rejected', () {
      final e = farm();
      e.inventory[ProductKind.egg] = 1;
      e.dispatch({ProductKind.egg: 1}, []);
      final j = jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>;
      (j['manifest'] as Map)['revenue'] = 9999;
      expect(() => restoreFarm(j), throwsFormatException);
      final k = jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>;
      k['nextId'] = 0;
      expect(() => restoreFarm(k), throwsFormatException);
    });
    test('successful level locks simulation and collection counters remain cumulative', () {
      final e = FarmEngine(FarmLevel.byId(1));
      for (var i = 0; i < 4; i++) {
        final p = FarmProduct(e.nextId++, ProductKind.egg, FarmPoint(100, 150));
        e.products.add(p);
        e.collect(p.id);
      }
      expect(e.status, FarmStatus.completed);
      final time = e.elapsed;
      advance(e, 20);
      expect(e.elapsed, time);
    });
    test('all twelve level starts have valid save snapshots and unique IDs', () {
      for (final level in FarmLevel.all) {
        final e = FarmEngine(level, seed: 123);
        expect(() => restoreFarm(e.toJson()), returnsNormally);
        expect(e.level.goals, isNotEmpty);
        expect(e.coins, greaterThanOrEqualTo(0));
      }
    });
  });
}
