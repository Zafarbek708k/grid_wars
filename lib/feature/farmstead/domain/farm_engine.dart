import 'dart:math' as math;
import 'farm_balance.dart';
import 'farm_levels.dart';
import 'farm_types.dart';

part 'farm_economy.dart';
part 'farm_simulation.dart';
part 'farm_helpers.dart';
part 'farm_serialization.dart';

/// Owns gameplay. Rendering never changes inventory, clocks or money.
class FarmEngine {
  final FarmLevel level;
  FarmStatus status = FarmStatus.playing;
  final List<FarmAnimal> animals = [];
  final List<FarmProduct> products = [];
  final List<GrassPatch> grass = [];
  final Map<ProductKind, int> inventory = {for (final k in ProductKind.values) k: 0};
  final Map<String, int> counters = {};
  int coins = 0, water = 10, wellTier = 0, warehouseTier = 0, truckTier = 0;
  int nextId = 1, rng, bearIndex = 0;
  double elapsed = 0, refillLeft = 0, tripLeft = 0, nextBearAt = -1;
  Map<String, dynamic>? manifest;
  String message = '';
  int feedbackId = 0;
  String feedback = '';
  final List<FarmEvent> events = [];
  late String runId;

  FarmEngine(this.level, {int seed = 731}) : rng = seed & 0x7fffffff {
    runId = '${DateTime.now().microsecondsSinceEpoch}-$seed';
    coins = level.coins;
    for (var i = 0; i < level.animals.length; i++) {
      for (var n = 0; n < level.animals[i]; n++) {
        spawnAnimal(AnimalKind.values[i]);
      }
    }
    for (final cell in [12, 14, 16, 30, 32, 34]) {
      grass.add(GrassPatch(cell));
    }
    if (level.bears.isNotEmpty) nextBearAt = level.bears.first;
  }

  double random() {
    rng = (rng * 1664525 + 1013904223) & 0x7fffffff;
    return rng / 2147483648;
  }

  FarmPoint randomPoint() => FarmPoint(24 + random() * 312, 120 + random() * 205);
  bool get playing => status == FarmStatus.playing;
  int get capacity => FarmBalance.capacity[warehouseTier];
  int get cargoUsed {
    final load = manifest;
    if (load == null) return 0;
    final goods = load['goods'] as Map;
    return (load['animals'] as List).length * 3 +
        goods.entries.fold<int>(
          0,
          (sum, entry) =>
              sum + (entry.value as int) * FarmBalance.volumes[ProductKind.values.byName(entry.key as String).index],
        );
  }

  int get used => inventory.entries.fold(0, (sum, e) => sum + e.value * FarmBalance.volumes[e.key.index]);
  int get reserved => animals.where((a) => a.kind == AnimalKind.cat).fold(0, (sum, a) {
    final p = products.where((p) => p.id == a.target).firstOrNull;
    return sum +
        (a.carrying != null
            ? FarmBalance.volumes[a.carrying!.index]
            : p == null
            ? 0
            : FarmBalance.volumes[p.kind.index]);
  });
  int get free => capacity - used - reserved;
  int get earned => counters['earn'] ?? 0;
  int get medal => elapsed <= level.gold
      ? 3
      : elapsed <= level.silver
      ? 2
      : 1;
  void signal(String key, {FarmPoint? at, ProductKind? product, AnimalKind? animal, int amount = 0}) {
    feedback = key;
    feedbackId++;
    if (events.length >= 32) events.removeAt(0);
    events.add(FarmEvent(key, at ?? FarmPoint(180, 180), product: product, animal: animal, amount: amount));
  }

  bool reject(String key) {
    message = key;
    signal('error');
    return false;
  }

  void count(String key, [int n = 1]) => counters[key] = (counters[key] ?? 0) + n;
  int progress(FarmGoal goal) => switch (goal.type) {
    'own' => animals.where((a) => a.kind.name == goal.kind).length,
    _ => counters['${goal.type}${goal.kind == null ? '' : ':${goal.kind}'}'] ?? 0,
  };
  void spawnAnimal(AnimalKind kind) {
    animals.add(FarmAnimal(nextId++, kind, randomPoint()));
  }

  void pause() {
    if (playing) status = FarmStatus.paused;
  }

  void resume() {
    if (status == FarmStatus.paused) status = FarmStatus.playing;
  }

  void tick(double dt) {
    if (!playing || dt <= 0) return;
    elapsed += dt;
    _updateEconomy(dt);
    for (final p in products) {
      p.age += dt;
    }
    products.removeWhere((p) => p.age >= 45);
    for (final g in grass) {
      g.age += dt;
    }
    grass.removeWhere((g) => g.age >= 30 || g.portions <= 0);
    _updateAnimals(dt);
    _updateHelpers(dt);
    _updateBears(dt);
    checkGoals();
    if (playing &&
        animals.isEmpty &&
        products.isEmpty &&
        manifest == null &&
        inventory.values.every((v) => v == 0) &&
        nextBearAt < 0 &&
        coins < 100) {
      status = FarmStatus.failed;
      signal('failed');
    }
  }

  void checkGoals() {
    if (playing && level.goals.every((g) => progress(g) >= g.count)) {
      status = FarmStatus.completed;
      signal('success');
    }
  }

  bool plant(double x, double y) {
    if (!playing) return false;
    if (x < 12 || x > 348 || y < 100 || y > 338) return false;
    final c = ((x - 28) / 38).round().clamp(0, 8), r = ((y - 116) / 38).round().clamp(0, 5);
    final cell = r * 9 + c;
    if (grass.any((g) => g.cell == cell)) return false;
    if (water <= 0) return reject('noWater');
    if (grass.length >= 24) return reject('grassLimit');
    water--;
    grass.add(GrassPatch(cell));
    message = '';
    signal('plant', at: grass.last.position);
    return true;
  }

  bool collect(int id) {
    if (!playing) return false;
    final p = products.where((p) => p.id == id).firstOrNull;
    if (p == null) return false;
    final cat = animals.where((a) => a.kind == AnimalKind.cat && a.target == id).firstOrNull;
    final released = cat == null ? 0 : FarmBalance.volumes[p.kind.index];
    if (free + released < FarmBalance.volumes[p.kind.index]) return reject('full');
    if (cat != null) cat.target = null;
    products.remove(p);
    inventory[p.kind] = inventory[p.kind]! + 1;
    count('collect:${p.kind.name}');
    message = '';
    signal('collect', at: p.position, product: p.kind);
    checkGoals();
    return true;
  }

  bool cageBear(int id) {
    if (!playing) return false;
    final b = animals.where((a) => a.id == id && a.kind == AnimalKind.bear).firstOrNull;
    if (b == null) return false;
    if (b.caged) {
      if (free < 6) return reject('full');
      inventory[ProductKind.cage] = inventory[ProductKind.cage]! + 1;
      animals.remove(b);
      signal('collect', at: b.position, product: ProductKind.cage);
      return true;
    }
    b.cageTaps++;
    b.tapAge = 0;
    signal('tap', at: b.position);
    if (b.cageTaps >= 5) {
      b.caged = true;
      b.cageAge = 0;
      if (!counters.containsKey('captured:${b.id}')) {
        count('captured:${b.id}');
        count('capture');
      }
      signal('cage', at: b.position);
      checkGoals();
    }
    return true;
  }
}
