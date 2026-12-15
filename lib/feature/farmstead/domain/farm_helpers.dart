part of 'farm_engine.dart';

extension FarmHelpers on FarmEngine {
  void _updateHelpers(double dt) {
    for (final a in animals.where((a) => a.kind == AnimalKind.cat)) {
      if (a.carrying != null) {
        if (a.position.moveToward(FarmPoint(180, 78), 50 * dt)) {
          final kind = a.carrying!;
          inventory[kind] = inventory[kind]! + 1;
          count('collect:${kind.name}');
          a.carrying = null;
          a.target = null;
          signal('collect', at: a.position, product: kind);
        }
        continue;
      }
      var p = products.where((p) => p.id == a.target).firstOrNull;
      if (p == null) {
        a.target = null;
        final claimed = animals.where((c) => c.kind == AnimalKind.cat && c.target != null).map((c) => c.target).toSet();
        final options =
            products.where((p) => !claimed.contains(p.id) && free >= FarmBalance.volumes[p.kind.index]).toList()
              ..sort((p, q) => a.position.distance(p.position).compareTo(a.position.distance(q.position)));
        p = options.firstOrNull;
        a.target = p?.id;
      }
      if (p != null) {
        if (a.position.moveToward(p.position, 50 * dt)) {
          a.carrying = p.kind;
          a.target = null;
          products.remove(p);
        }
      } else {
        _wander(a, dt);
      }
    }
    for (final a in animals.where((a) => a.kind == AnimalKind.dog)) {
      if (a.target != null) {
        final b = animals.where((b) => b.id == a.target && !b.caged).firstOrNull;
        if (b == null) {
          a.target = null;
          a.cooldown = 20;
          a.actionTime = 0;
        } else {
          a.position.moveToward(b.position, 65 * dt);
          if (a.position.distance(b.position) <= 30) a.actionTime -= dt;
          if (a.actionTime <= 0) {
            a.actionTime = 0;
            a.target = null;
            a.cooldown = 20;
          }
        }
      } else if (a.cooldown > 0) {
        a.cooldown = math.max(0, a.cooldown - dt);
      } else {
        final claimed = animals.where((d) => d.kind == AnimalKind.dog).map((d) => d.target).toSet();
        final bears = animals.where((b) => b.kind == AnimalKind.bear && !b.caged && !claimed.contains(b.id)).toList()
          ..sort((b, c) => a.position.distance(b.position).compareTo(a.position.distance(c.position)));
        if (bears.isNotEmpty) {
          a.target = bears.first.id;
          a.actionTime = 8;
        } else {
          _wander(a, dt);
        }
      }
    }
  }
}
