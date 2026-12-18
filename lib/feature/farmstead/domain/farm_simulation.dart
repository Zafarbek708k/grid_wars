part of 'farm_engine.dart';

extension FarmSimulation on FarmEngine {
  void _wander(FarmAnimal a, double dt) {
    if (a.position.moveToward(a.destination, 14 * dt)) a.destination = randomPoint();
  }

  void _updateAnimals(double dt) {
    final removed = <FarmAnimal>[];
    final occupied = <int>{};
    for (final a in animals.where((a) => a.producer)) {
      a.hunger = math.max(0, a.hunger - 1.5 * dt);
      if (a.hunger == 0) {
        a.grace += dt;
        if (a.grace >= 12) {
          removed.add(a);
          message = 'hungry';
          signal('hungry', at: a.position, animal: a.kind);
          continue;
        }
      } else {
        a.grace = 0;
      }
      GrassPatch? patch;
      if (a.target != null) patch = grass.where((g) => g.cell == a.target && !occupied.contains(g.cell)).firstOrNull;
      if (a.hunger < 60 && patch == null) {
        final available = grass.where((g) => !occupied.contains(g.cell)).toList()
          ..sort((g, h) => a.position.distance(g.position).compareTo(a.position.distance(h.position)));
        patch = available.firstOrNull;
        a.target = patch?.cell;
      }
      if (patch != null && a.hunger < 95) {
        occupied.add(patch.cell);
        if (a.position.moveToward(patch.position, 24 * dt)) {
          a.actionTime += dt;
          if (a.actionTime >= 2) {
            a.actionTime = 0;
            a.hunger = math.min(100, a.hunger + 35);
            patch.portions--;
            if (patch.portions <= 0) {
              grass.remove(patch);
              a.target = null;
            }
          }
        }
      } else {
        a.target = null;
        a.actionTime = 0;
        _wander(a, dt);
      }
      if (a.hunger > 20) a.production += dt;
      if (a.production >= FarmBalance.production[a.kind.index] && products.length < 30) {
        a.production = 0;
        products.add(
          FarmProduct(
            nextId++,
            ProductKind.values[a.kind.index],
            FarmPoint((a.position.x + 12).clamp(18, 342), (a.position.y + 14).clamp(108, 338)),
          ),
        );
      }
    }
    animals.removeWhere(removed.contains);
  }

  void _updateBears(double dt) {
    if (nextBearAt >= 0 && elapsed >= nextBearAt - 2 && !counters.containsKey('warning:$bearIndex')) {
      count('warning:$bearIndex');
      message = 'bearWarning';
      signal('bear');
    }
    if (nextBearAt >= 0 && elapsed >= nextBearAt && animals.where((a) => a.kind == AnimalKind.bear).length < 2) {
      final p = randomPoint();
      if (animals.where((a) => a.producer).every((a) => a.position.distance(p) > 45)) {
        final b = FarmAnimal(nextId++, AnimalKind.bear, p)..cooldown = 5;
        animals.add(b);
        signal('bear', at: b.position);
        bearIndex++;
        nextBearAt = bearIndex < level.bears.length
            ? level.bears[bearIndex]
            : level.bearRepeat > 0
            ? elapsed + level.bearRepeat
            : -1;
      }
    }
    for (final b in animals.where((a) => a.kind == AnimalKind.bear).toList()) {
      if (b.caged) {
        b.cageAge += dt;
        if (b.cageAge >= 20) {
          b.caged = false;
          b.cageTaps = 0;
          b.cooldown = 3;
          message = 'escape';
          signal('escape', at: b.position);
        }
        continue;
      }
      b.tapAge += dt;
      if (b.tapAge >= 2 && b.cageTaps > 0) {
        b.cageTaps--;
        b.tapAge = 1;
      }
      b.cooldown = math.max(0, b.cooldown - dt);
      final held = animals.any(
        (a) =>
            a.kind == AnimalKind.dog && a.target == b.id && a.actionTime > 0 && a.position.distance(b.position) <= 30,
      );
      if (held || b.cooldown > 0) continue;
      final prey = animals.where((a) => a.producer).toList()
        ..sort((a, c) => b.position.distance(a.position).compareTo(b.position.distance(c.position)));
      if (prey.isEmpty) {
        _wander(b, dt);
        continue;
      }
      if (b.position.moveToward(prey.first.position, 18 * dt)) {
        animals.remove(prey.first);
        b.cooldown = 5;
        message = 'flee';
        signal('flee', at: prey.first.position, animal: prey.first.kind);
      }
    }
  }
}
