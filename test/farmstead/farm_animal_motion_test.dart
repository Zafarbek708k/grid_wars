import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_types.dart';
import 'package:grid_wars/feature/farmstead/game/farm_animal_motion.dart';

void main() {
  late FarmAnimal animal;
  late FarmAnimalMotion motion;
  setUp(() {
    animal = FarmAnimal(1, AnimalKind.duck, FarmPoint(100, 150));
    motion = FarmAnimalMotion()..update([animal], 1 / 30, playing: true);
  });

  test('walking uses travelled distance and faces the movement direction', () {
    animal.position.x += 12;
    motion.update([animal], 1 / 30, playing: true);
    final pose = motion.poseFor(animal.id)!;
    expect(pose.clip, FarmAnimalClip.walk);
    expect(pose.facing, 1);
    expect(pose.frame(), inInclusiveRange(0, 7));
    animal.position.x -= 4;
    motion.update([animal], 1 / 30, playing: true);
    expect(pose.facing, -1);
  });

  test('arrived producers eat while approaching producers keep walking', () {
    animal.target = 12;
    animal.actionTime = 0.5;
    animal.position.x += 1;
    motion.update([animal], 1 / 30, playing: true);
    expect(motion.poseFor(animal.id)!.clip, FarmAnimalClip.walk);
    motion.update([animal], 1 / 30, playing: true);
    expect(motion.poseFor(animal.id)!.clip, FarmAnimalClip.eat);
  });

  test('pause preserves the current frame and clip', () {
    animal.position.x += 5;
    motion.update([animal], 1 / 30, playing: true);
    final pose = motion.poseFor(animal.id)!;
    final before = pose.frame(), clip = pose.clip;
    for (var i = 0; i < 60; i++) {
      motion.update([animal], 1 / 30, playing: false);
    }
    expect(pose.frame(), before);
    expect(pose.clip, clip);
  });

  test('caged bears never play a walking clip', () {
    final bear = FarmAnimal(2, AnimalKind.bear, FarmPoint(80, 180))..caged = true;
    motion.update([bear], 1 / 30, playing: true);
    bear.position.x += 2;
    motion.update([bear], 1 / 30, playing: true);
    expect(motion.poseFor(bear.id)!.clip, FarmAnimalClip.idle);
  });

  test('removed entities are discarded and reduced motion uses a static frame', () {
    expect(motion.poseFor(animal.id)!.frame(reduceMotion: true), 0);
    motion.update([], 1 / 30, playing: true);
    expect(motion.poseFor(animal.id), isNull);
  });
}
