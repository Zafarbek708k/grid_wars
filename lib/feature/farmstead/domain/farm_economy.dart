part of 'farm_engine.dart';

extension FarmEconomy on FarmEngine {
  bool canAffordUpgrade(int building) {
    if (building < 0 || building > 2) return false;
    final tier = [wellTier, warehouseTier, truckTier][building];
    return tier >= 0 && tier < 2 && coins >= FarmBalance.upgradeCosts[building][tier];
  }

  bool refill() {
    if (!playing) return false;
    if (refillLeft > 0) return reject('wellBusy');
    if (water >= FarmBalance.wellCapacity[wellTier]) return reject('waterFull');
    if (coins < 20) return reject('poor');
    coins -= 20;
    refillLeft = 3;
    message = '';
    signal('water', at: FarmPoint(54, 60));
    return true;
  }

  bool buy(AnimalKind kind) {
    if (!playing || kind == AnimalKind.bear) return false;
    if (level.id < FarmBalance.unlock(kind)) return reject('locked');
    if (coins < FarmBalance.buy[kind.index]) return reject('poor');
    final n = animals.where((a) => kind.index < 3 ? a.producer : a.kind == kind).length;
    if (n >= (kind.index < 3 ? 12 : 2)) return reject('animalLimit');
    coins -= FarmBalance.buy[kind.index];
    spawnAnimal(kind);
    message = '';
    signal('buy', at: animals.last.position);
    checkGoals();
    return true;
  }

  bool upgrade(int building) {
    if (!playing || building < 0 || building > 2) return false;
    final tier = [wellTier, warehouseTier, truckTier][building];
    if (tier >= 2) return reject('maxUpgrade');
    final cost = FarmBalance.upgradeCosts[building][tier];
    if (coins < cost) return reject('poor');
    coins -= cost;
    if (building == 0) {
      wellTier++;
    } else if (building == 1) {
      warehouseTier++;
    } else {
      truckTier++;
    }
    message = '';
    signal('buy');
    return true;
  }

  /// Drafts do not mutate inventory. Dispatch revalidates the whole load.
  bool dispatch(Map<ProductKind, int> goods, List<int> animalIds) {
    if (!playing) return false;
    if (manifest != null) return reject('truckBusy');
    if (animalIds.toSet().length != animalIds.length || goods.values.any((v) => v < 0)) return reject('invalidLoad');
    final selected = <FarmAnimal>[];
    for (final id in animalIds) {
      final a = animals.where((a) => a.id == id).firstOrNull;
      if (a == null ||
          a.kind == AnimalKind.bear ||
          a.carrying != null ||
          (a.kind == AnimalKind.dog && a.target != null)) {
        return reject('animalBusy');
      }
      selected.add(a);
    }
    var volume = selected.length * 3, revenue = 0;
    for (final e in goods.entries) {
      if (e.value > inventory[e.key]!) return reject('invalidLoad');
      volume += e.value * FarmBalance.volumes[e.key.index];
      revenue += e.value * FarmBalance.prices[e.key.index];
    }
    for (final a in selected) {
      revenue += FarmBalance.sellAnimal[a.kind.index];
    }
    if (volume == 0) return reject('emptyLoad');
    if (volume > FarmBalance.truckCapacity[truckTier]) return reject('cargoFull');
    for (final e in goods.entries) {
      inventory[e.key] = inventory[e.key]! - e.value;
    }
    for (final a in selected) {
      animals.remove(a);
    }
    manifest = {
      'goods': {for (final e in goods.entries) e.key.name: e.value},
      'animals': selected.map((a) => a.kind.name).toList(),
      'revenue': revenue,
      'duration': FarmBalance.tripSeconds[truckTier],
    };
    tripLeft = FarmBalance.tripSeconds[truckTier];
    message = '';
    signal('truck', at: FarmPoint(300, 65));
    return true;
  }

  void _updateEconomy(double dt) {
    if (refillLeft > 0) {
      refillLeft = math.max(0, refillLeft - dt);
      if (refillLeft == 0) {
        water = FarmBalance.wellCapacity[wellTier];
        signal('waterDone', at: FarmPoint(54, 60));
      }
    }
    if (manifest != null) {
      tripLeft = math.max(0, tripLeft - dt);
      if (tripLeft == 0) {
        final m = manifest!;
        manifest = null;
        final revenue = m['revenue'] as int;
        coins += revenue;
        count('earn', revenue);
        for (final e in (m['goods'] as Map).entries) {
          count('sell:${e.key}', e.value as int);
        }
        for (final kind in m['animals'] as List) {
          count('sellAnimal:$kind');
        }
        signal('sale', at: FarmPoint(295, 55), amount: revenue);
      }
    }
  }
}
