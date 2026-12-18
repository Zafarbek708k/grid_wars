part of 'farm_engine.dart';

extension FarmSerialization on FarmEngine {
  Map<String, dynamic> toJson() => {
    'level': level.id,
    'status': status.name,
    'runId': runId,
    'rng': rng,
    'nextId': nextId,
    'coins': coins,
    'water': water,
    'elapsed': elapsed,
    'refillLeft': refillLeft,
    'tripLeft': tripLeft,
    'wellTier': wellTier,
    'warehouseTier': warehouseTier,
    'truckTier': truckTier,
    'bearIndex': bearIndex,
    'nextBearAt': nextBearAt,
    'manifest': manifest,
    'animals': animals.map((a) => a.toJson()).toList(),
    'products': products.map((p) => p.toJson()).toList(),
    'grass': grass.map((g) => g.toJson()).toList(),
    'inventory': {for (final e in inventory.entries) e.key.name: e.value},
    'counters': counters,
  };
}

FarmEngine restoreFarm(Map<String, dynamic> j) {
  final level = j['level'] as int;
  if (level < 1 || level > FarmLevel.all.length) throw const FormatException('Invalid level');
  final e = FarmEngine(FarmLevel.byId(level));
  e.status = FarmStatus.values.byName(j['status'] as String);
  if (e.status == FarmStatus.playing) e.status = FarmStatus.paused;
  e.runId = j['runId'] as String;
  e.rng = j['rng'] as int;
  e.nextId = j['nextId'] as int;
  e.coins = j['coins'] as int;
  e.water = j['water'] as int;
  e.elapsed = (j['elapsed'] as num).toDouble();
  e.refillLeft = (j['refillLeft'] as num).toDouble();
  e.tripLeft = (j['tripLeft'] as num).toDouble();
  e.wellTier = j['wellTier'] as int;
  e.warehouseTier = j['warehouseTier'] as int;
  e.truckTier = j['truckTier'] as int;
  e.bearIndex = j['bearIndex'] as int;
  e.nextBearAt = (j['nextBearAt'] as num).toDouble();
  e.manifest = j['manifest'] == null ? null : Map<String, dynamic>.from(j['manifest'] as Map);
  e.animals
    ..clear()
    ..addAll((j['animals'] as List).map((a) => FarmAnimal.fromJson(Map<String, dynamic>.from(a as Map))));
  e.products
    ..clear()
    ..addAll((j['products'] as List).map((p) => FarmProduct.fromJson(Map<String, dynamic>.from(p as Map))));
  e.grass
    ..clear()
    ..addAll((j['grass'] as List).map((g) => GrassPatch.fromJson(Map<String, dynamic>.from(g as Map))));
  for (final k in ProductKind.values) {
    e.inventory[k] = (j['inventory'] as Map)[k.name] as int;
  }
  e.counters.addAll(Map<String, int>.from(j['counters'] as Map));
  bool validTime(double n) => n.isFinite && n >= 0;
  bool validPoint(FarmPoint p) => p.x.isFinite && p.y.isFinite && p.x >= 0 && p.x <= 360 && p.y >= 0 && p.y <= 400;
  if ([e.wellTier, e.warehouseTier, e.truckTier].any((t) => t < 0 || t > 2) ||
      e.coins < 0 ||
      e.water < 0 ||
      e.water > FarmBalance.wellCapacity[e.wellTier] ||
      e.rng < 0 ||
      e.rng > 0x7fffffff ||
      e.nextId < 1 ||
      ![e.elapsed, e.refillLeft, e.tripLeft].every(validTime) ||
      e.bearIndex < 0 ||
      !e.nextBearAt.isFinite ||
      e.refillLeft > 3 ||
      e.tripLeft > 12 ||
      (e.manifest == null ? e.tripLeft != 0 : e.tripLeft <= 0) ||
      e.animals.length > 18 ||
      e.products.length > 30 ||
      e.grass.length > 24 ||
      e.inventory.values.any((n) => n < 0) ||
      e.counters.values.any((n) => n < 0)) {
    throw const FormatException('Invalid farm');
  }
  final ids = [...e.animals.map((a) => a.id), ...e.products.map((p) => p.id)];
  if (ids.toSet().length != ids.length || ids.any((id) => id < 1 || id >= e.nextId)) {
    throw const FormatException('Invalid IDs');
  }
  for (final a in e.animals) {
    if (!validPoint(a.position) ||
        !validPoint(a.destination) ||
        a.hunger < 0 ||
        a.hunger > 100 ||
        ![a.hunger, a.production, a.grace, a.actionTime, a.cooldown, a.cageAge, a.tapAge].every(validTime) ||
        a.cageTaps < 0 ||
        a.cageTaps > 5) {
      throw const FormatException('Invalid animal');
    }
  }
  if (e.products.any((p) => !validPoint(p.position) || !validTime(p.age)) ||
      e.grass.any((g) => g.cell < 0 || g.cell >= 54 || g.portions < 1 || g.portions > 3 || !validTime(g.age)) ||
      e.grass.map((g) => g.cell).toSet().length != e.grass.length ||
      e.free < 0) {
    throw const FormatException('Invalid inventory');
  }
  if (e.manifest != null) {
    final m = e.manifest!;
    // Older saves did not store the departure duration. Keep those readable,
    // including trips whose truck was upgraded while already on the road.
    final duration = m['duration'] ?? math.max(e.tripLeft, FarmBalance.tripSeconds[e.truckTier]);
    if (duration is! num ||
        !duration.isFinite ||
        duration < FarmBalance.tripSeconds.last ||
        duration > FarmBalance.tripSeconds.first ||
        e.tripLeft > duration) {
      throw const FormatException('Invalid trip duration');
    }
    m['duration'] = duration.toDouble();
    final goods = Map<String, int>.from(m['goods'] as Map);
    final kinds = (m['animals'] as List).cast<String>();
    var revenue = 0, volume = kinds.length * 3;
    for (final g in goods.entries) {
      final k = ProductKind.values.byName(g.key);
      if (g.value < 0) throw const FormatException('Invalid cargo');
      revenue += g.value * FarmBalance.prices[k.index];
      volume += g.value * FarmBalance.volumes[k.index];
    }
    for (final name in kinds) {
      final k = AnimalKind.values.byName(name);
      if (k == AnimalKind.bear) throw const FormatException('Invalid cargo animal');
      revenue += FarmBalance.sellAnimal[k.index];
    }
    if (m['revenue'] is! int ||
        m['revenue'] != revenue ||
        volume <= 0 ||
        volume > FarmBalance.truckCapacity[e.truckTier]) {
      throw const FormatException('Invalid manifest');
    }
  }
  return e;
}
