import 'dart:math' as math;

enum FarmStatus { playing, paused, completed, failed }

enum AnimalKind { duck, sheep, cow, cat, dog, bear }

enum ProductKind { egg, wool, milk, cage }

class FarmPoint {
  double x, y;
  FarmPoint(this.x, this.y);
  double distance(FarmPoint other) => math.sqrt(math.pow(x - other.x, 2) + math.pow(y - other.y, 2));
  bool moveToward(FarmPoint target, double amount) {
    final d = distance(target);
    if (d <= amount) {
      x = target.x;
      y = target.y;
      return true;
    }
    x += (target.x - x) * amount / d;
    y += (target.y - y) * amount / d;
    return false;
  }

  List<double> toJson() => [x, y];
  factory FarmPoint.fromJson(List<dynamic> data) => FarmPoint((data[0] as num).toDouble(), (data[1] as num).toDouble());
}

class FarmAnimal {
  final int id;
  final AnimalKind kind;
  FarmPoint position, destination;
  double hunger = 100, production = 0, grace = 0, actionTime = 0, cooldown = 0;
  int? target;
  ProductKind? carrying;
  bool caged = false;
  int cageTaps = 0;
  double cageAge = 0, tapAge = 0;
  FarmAnimal(this.id, this.kind, this.position) : destination = FarmPoint(position.x, position.y);
  bool get producer => kind.index <= AnimalKind.cow.index;
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'position': position.toJson(),
    'destination': destination.toJson(),
    'hunger': hunger,
    'production': production,
    'grace': grace,
    'actionTime': actionTime,
    'cooldown': cooldown,
    'target': target,
    'carrying': carrying?.name,
    'caged': caged,
    'cageTaps': cageTaps,
    'cageAge': cageAge,
    'tapAge': tapAge,
  };
  factory FarmAnimal.fromJson(Map<String, dynamic> j) {
    final a = FarmAnimal(
      j['id'] as int,
      AnimalKind.values.byName(j['kind'] as String),
      FarmPoint.fromJson(j['position'] as List),
    );
    a.destination = FarmPoint.fromJson(j['destination'] as List);
    a.hunger = (j['hunger'] as num).toDouble();
    a.production = (j['production'] as num).toDouble();
    a.grace = (j['grace'] as num).toDouble();
    a.actionTime = (j['actionTime'] as num).toDouble();
    a.cooldown = (j['cooldown'] as num).toDouble();
    a.target = j['target'] as int?;
    a.carrying = j['carrying'] == null ? null : ProductKind.values.byName(j['carrying'] as String);
    a.caged = j['caged'] as bool;
    a.cageTaps = j['cageTaps'] as int;
    a.cageAge = (j['cageAge'] as num).toDouble();
    a.tapAge = (j['tapAge'] as num).toDouble();
    return a;
  }
}

class FarmProduct {
  final int id;
  final ProductKind kind;
  final FarmPoint position;
  double age;
  FarmProduct(this.id, this.kind, this.position, {this.age = 0});
  Map<String, dynamic> toJson() => {'id': id, 'kind': kind.name, 'position': position.toJson(), 'age': age};
  factory FarmProduct.fromJson(Map<String, dynamic> j) => FarmProduct(
    j['id'] as int,
    ProductKind.values.byName(j['kind'] as String),
    FarmPoint.fromJson(j['position'] as List),
    age: (j['age'] as num).toDouble(),
  );
}

class GrassPatch {
  final int cell;
  int portions;
  double age;
  GrassPatch(this.cell, {this.portions = 3, this.age = 0});
  FarmPoint get position => FarmPoint(28 + (cell % 9) * 38, 116 + (cell ~/ 9) * 38);
  Map<String, dynamic> toJson() => {'cell': cell, 'portions': portions, 'age': age};
  factory GrassPatch.fromJson(Map<String, dynamic> j) =>
      GrassPatch(j['cell'] as int, portions: j['portions'] as int, age: (j['age'] as num).toDouble());
}

class FarmGoal {
  final String type;
  final String? kind;
  final int count;
  const FarmGoal(this.type, this.count, [this.kind]);
}

/// Transient feedback only; never persisted or used to calculate rewards.
class FarmEvent {
  final String key;
  final FarmPoint position;
  final ProductKind? product;
  final AnimalKind? animal;
  final int amount;
  FarmEvent(this.key, FarmPoint at, {this.product, this.animal, this.amount = 0}) : position = FarmPoint(at.x, at.y);
}
