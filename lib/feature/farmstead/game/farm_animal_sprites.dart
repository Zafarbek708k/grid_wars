import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import '../domain/farm_types.dart';
import 'farm_animal_motion.dart';

/// A shared, once-decoded atlas per species, used by Flame and the menu.
class FarmAnimalSprites {
  FarmAnimalSprites._();
  static final instance = FarmAnimalSprites._();
  final Map<AnimalKind, ui.Image> _images = {};
  final Map<AnimalKind, List<ui.Rect>> _frames = {};
  final ui.Paint _paint = ui.Paint()
    ..isAntiAlias = true
    ..filterQuality = ui.FilterQuality.medium;
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      await Future.wait(
        AnimalKind.values.map((kind) async {
          if (_images.containsKey(kind)) return;
          final bytes = await rootBundle.load('assets/images/farmstead/${kind.name}.webp');
          final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          try {
            final image = (await codec.getNextFrame()).image;
            if (image.width % 4 != 0 || image.height % 4 != 0) {
              image.dispose();
              throw StateError('Invalid ${kind.name} animation atlas');
            }
            _images[kind] = image;
            final w = image.width / 4, h = image.height / 4;
            _frames[kind] = List.generate(16, (i) => ui.Rect.fromLTWH(i % 4 * w, i ~/ 4 * h, w, h));
          } finally {
            codec.dispose();
          }
        }),
      );
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  bool draw(ui.Canvas canvas, AnimalKind kind, {FarmAnimalPose? pose, bool reduceMotion = false, double scale = 1}) {
    final image = _images[kind];
    if (image == null) return false;
    final clip = pose?.clip ?? FarmAnimalClip.idle;
    final index = reduceMotion
        ? 0
        : switch (clip) {
            FarmAnimalClip.idle => pose?.frame() ?? 0,
            FarmAnimalClip.walk => 4 + pose!.frame(),
            FarmAnimalClip.eat => 12 + pose!.frame(),
          };
    final size =
        switch (kind) {
          AnimalKind.duck => 64.0,
          AnimalKind.sheep => 74.0,
          AnimalKind.cow => 84.0,
          AnimalKind.cat => 66.0,
          AnimalKind.dog => 72.0,
          AnimalKind.bear => 90.0,
        } *
        scale;
    canvas.save();
    canvas.scale((pose?.facing ?? 1).toDouble(), 1);
    canvas.drawImageRect(image, _frames[kind]![index], ui.Rect.fromLTWH(-size / 2, -size * 0.7, size, size), _paint);
    canvas.restore();
    return true;
  }
}
