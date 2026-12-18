import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import '../domain/farm_types.dart';
import 'farm_buildings.dart';
import 'farm_building_status.dart';
import '../presentation/farm_cubit.dart';
import 'farm_art.dart';
import 'farm_scenery.dart';
import 'farm_feedback.dart';
import 'farm_effects.dart';
import 'farm_animal_motion.dart';
import 'farm_animal_sprites.dart';
import 'farm_grass_art.dart';
import 'farm_building_upgrades.dart';

enum FarmBuilding { well, warehouse, truck, upgradeWell, upgradeWarehouse, upgradeTruck }

class FarmGame extends FlameGame {
  FarmGame(this.cubit);
  final FarmCubit cubit;
  final feedback = FarmFeedback();
  final effects = FarmEffects();
  final motion = FarmAnimalMotion();
  final buildingStatus = FarmBuildingStatus();
  final grassArt = FarmGrassArt();
  bool reduceMotion = false;
  double _accumulator = 0, visualTime = 0;
  String? _run;
  final Map<int, Offset> _previous = {};
  double get sceneScale => math.min(size.x / 360, size.y / 400);
  Offset get sceneOffset => Offset((size.x - 360 * sceneScale) / 2, (size.y - 400 * sceneScale) / 2);
  @override
  Color backgroundColor() => const Color(0xffcceadb);
  @override
  Future<void> onLoad() async {
    await FarmAnimalSprites.instance.load();
    await add(_FarmScene(this));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final currentRun = cubit.engine?.runId;
    if (_run != currentRun) {
      _run = currentRun;
      _previous.clear();
      motion.clear();
      effects.clear();
    }
    if (cubit.engine?.playing == true && !cubit.inMenu) {
      visualTime += dt.clamp(0, 0.15);
    }
    if (!cubit.inMenu &&
        !cubit.backgrounded &&
        (cubit.engine?.playing == true || cubit.engine?.status == FarmStatus.completed)) {
      effects.update(dt.clamp(0, 0.15));
    }
    _accumulator += dt.clamp(0, 0.15);
    while (_accumulator >= 1 / 30) {
      final animals = cubit.engine?.animals;
      if (cubit.engine?.playing == true && animals != null) {
        _previous
          ..clear()
          ..addEntries(animals.map((a) => MapEntry(a.id, Offset(a.position.x, a.position.y))));
      }
      cubit.tick(1 / 30);
      final e = cubit.engine;
      if (e != null) motion.update(e.animals, 1 / 30, playing: e.playing && !cubit.inMenu);
      _accumulator -= 1 / 30;
    }
    final e = cubit.engine;
    if (e != null && e.events.isNotEmpty) {
      for (final event in e.events) {
        if (event.key == 'sale') cubit.celebrateSale();
        effects.add(event, reduceMotion: reduceMotion);
        feedback.effect(event.key, sound: cubit.sound, vibration: cubit.vibration);
      }
      e.events.clear();
    }
    feedback.music(cubit.sound && !cubit.inMenu && e?.playing == true);
  }

  Offset positionOf(FarmAnimal a) {
    final current = Offset(a.position.x, a.position.y);
    if (cubit.engine?.playing != true) return current;
    return Offset.lerp(_previous[a.id] ?? current, current, (_accumulator * 30).clamp(0, 1))!;
  }

  FarmBuilding? tap(Offset p) {
    final e = cubit.engine;
    if (e == null || !e.playing || sceneScale <= 0) return null;
    final local = (p - sceneOffset) / sceneScale;
    if (local.dx < 0 || local.dx > 360 || local.dy < 0 || local.dy > 400) return null;
    final point = FarmPoint(local.dx, local.dy);
    final upgrade = FarmBuildingUpgrades.hit(e, local, sceneScale);
    if (upgrade != null) {
      return [FarmBuilding.upgradeWell, FarmBuilding.upgradeWarehouse, FarmBuilding.upgradeTruck][upgrade];
    }
    if (point.y < 101) {
      if (point.x < 110) return FarmBuilding.well;
      if (point.x < 240) return FarmBuilding.warehouse;
      return FarmBuilding.truck;
    }
    final hit = math.max(25.0, 24 / sceneScale);
    final bears = e.animals.where((a) => a.kind == AnimalKind.bear && _hitsAnimal(a, point, hit)).toList()
      ..sort((a, b) => a.position.distance(point).compareTo(b.position.distance(point)));
    if (bears.isNotEmpty) {
      cubit.action((e) => e.cageBear(bears.first.id));
      return null;
    }
    final products = e.products.where((a) => a.position.distance(point) < hit).toList()
      ..sort((a, b) => a.position.distance(point).compareTo(b.position.distance(point)));
    if (products.isNotEmpty) {
      cubit.action((e) => e.collect(products.first.id));
      return null;
    }
    if (e.animals.any((a) => _hitsAnimal(a, point, hit))) return null;
    cubit.action((e) => e.plant(local.dx, local.dy));
    return null;
  }

  bool _hitsAnimal(FarmAnimal animal, FarmPoint point, double minimum) {
    final large = animal.kind == AnimalKind.bear || animal.kind == AnimalKind.cow;
    final rx = math.max(large ? 39.0 : 27.0, minimum);
    final ry = math.max(large ? 43.0 : 34.0, minimum);
    final dx = (point.x - animal.position.x) / rx;
    final dy = (point.y - animal.position.y + 10) / ry;
    return dx * dx + dy * dy <= 1;
  }

  @override
  void onRemove() {
    effects.clear();
    buildingStatus.dispose();
    unawaited(feedback.dispose());
    super.onRemove();
  }
}

class _FarmScene extends Component {
  _FarmScene(this.farm);
  final FarmGame farm;
  final Paint _paint = Paint();
  @override
  void render(Canvas c) {
    final e = farm.cubit.engine;
    if (e == null || farm.cubit.inMenu) return;
    c.save();
    final offset = farm.sceneOffset;
    c.translate(offset.dx, offset.dy);
    c.scale(farm.sceneScale);
    final decorTime = farm.reduceMotion ? 0.0 : farm.visualTime;
    FarmScenery.background(c, decorTime);
    for (final g in e.grass) {
      farm.grassArt.draw(c, g, decorTime, reduceMotion: farm.reduceMotion);
    }
    FarmBuildings.draw(c, e, decorTime, reduceMotion: farm.reduceMotion);
    farm.buildingStatus.render(c, e);
    FarmBuildingUpgrades.draw(c, e);
    final ordered = e.animals.toList()..sort((a, b) => a.position.y.compareTo(b.position.y));
    for (final a in ordered) {
      FarmArt.animal(
        c,
        a,
        decorTime,
        at: farm.positionOf(a),
        pose: farm.motion.poseFor(a.id),
        reduceMotion: farm.reduceMotion,
      );
    }
    for (final p in e.products) {
      if (p.age > 37 && (farm.visualTime * 5).floor().isEven) continue;
      c.save();
      c.translate(p.position.x, p.position.y);
      if (!farm.reduceMotion && p.age < 0.3) c.scale(0.55 + 0.45 * (p.age / 0.3));
      FarmArt.circle(c, 0, 0, 17, const Color(0x66fff3ba));
      FarmArt.product(c, p.kind, farm.visualTime);
      c.restore();
    }
    for (final a in ordered.where((a) => a.kind == AnimalKind.bear && !a.caged && a.cageTaps > 0)) {
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xffffd883);
      c.drawArc(
        Rect.fromCircle(center: Offset(a.position.x, a.position.y), radius: 30),
        -math.pi / 2,
        math.pi * 2 * a.cageTaps / 5,
        false,
        _paint,
      );
      _paint.style = PaintingStyle.fill;
    }
    farm.effects.render(c);
    c.restore();
  }
}
