import 'dart:math' as math;
import '../domain/farm_types.dart';

enum FarmAnimalClip { idle, walk, eat }

/// Visual state only: clocks and facing never alter the saved simulation.
class FarmAnimalPose {
  FarmAnimalPose(FarmAnimal animal)
    : x = animal.position.x,
      y = animal.position.y,
      elapsed = (animal.id * 0.381) % 1,
      stride = (animal.id * 1.618) % 8,
      facing = animal.id.isEven ? -1 : 1;

  double x, y, elapsed, stride;
  int facing;
  FarmAnimalClip clip = FarmAnimalClip.idle;

  int frame({bool reduceMotion = false}) {
    if (reduceMotion) return 0;
    return switch (clip) {
      FarmAnimalClip.idle => (elapsed * 3).floor() % 4,
      FarmAnimalClip.walk => stride.floor() % 8,
      FarmAnimalClip.eat => (elapsed * 6).floor() % 4,
    };
  }
}

class FarmAnimalMotion {
  final Map<int, FarmAnimalPose> _poses = {};

  void clear() => _poses.clear();
  FarmAnimalPose? poseFor(int id) => _poses[id];

  /// Called after fixed simulation steps, so high refresh rates cannot turn
  /// a walking animal idle between two physics updates.
  void update(List<FarmAnimal> animals, double dt, {required bool playing}) {
    final active = animals.map((a) => a.id).toSet();
    _poses.removeWhere((id, _) => !active.contains(id));
    for (final animal in animals) {
      final pose = _poses.putIfAbsent(animal.id, () => FarmAnimalPose(animal));
      final dx = animal.position.x - pose.x, dy = animal.position.y - pose.y;
      final distance = math.sqrt(dx * dx + dy * dy);
      pose.x = animal.position.x;
      pose.y = animal.position.y;
      if (!playing || dt <= 0) continue;
      if (dx.abs() > 0.025) pose.facing = dx < 0 ? -1 : 1;
      final eating = animal.producer && animal.target != null && animal.actionTime > 0 && distance < 0.1;
      final next = animal.caged
          ? FarmAnimalClip.idle
          : eating
          ? FarmAnimalClip.eat
          : distance > 0.01
          ? FarmAnimalClip.walk
          : FarmAnimalClip.idle;
      if (pose.clip != next) {
        pose.clip = next;
        pose.elapsed = 0;
      }
      pose.elapsed += dt;
      // Feet advance with travelled distance, including the faster helpers.
      if (next == FarmAnimalClip.walk) pose.stride += distance * 0.48;
    }
  }
}
