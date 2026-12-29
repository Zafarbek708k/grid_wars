import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Anchors in a 240 × 240 cell, measured at the feet below the pelvis or shell.
/// The same pivot is used for left/right mirroring and for changes in height.
enum CharacterSheet {
  hero('hero', 230, [
    Offset(133, 233),
    Offset(133, 233),
    Offset(133, 233),
    Offset(117, 232),
    Offset(126, 231),
    Offset(123, 231),
    Offset(128, 231),
    Offset(121, 231),
    Offset(124, 217),
    Offset(123, 225),
    Offset(128, 226),
    Offset(122, 230),
    Offset(123, 236),
    Offset(121, 188),
    Offset(122, 225),
    Offset(123, 235),
  ]),
  crew('crew', 226, [
    // Fox and robot share one texture. Each has four poses and a four-step run.
    Offset(142, 233), Offset(129, 234), Offset(137, 186), Offset(139, 233),
    Offset(127, 226), Offset(127, 232), Offset(127, 220), Offset(130, 233),
    Offset(135, 229), Offset(121, 229), Offset(125, 177), Offset(128, 229),
    Offset(124, 223), Offset(127, 230), Offset(123, 211), Offset(127, 230),
  ]),
  turtle('turtle', 176, [
    Offset(117, 215),
    Offset(117, 216),
    Offset(117, 215),
    Offset(117, 214),
    Offset(118, 213),
    Offset(119, 213),
    Offset(120, 212),
    Offset(118, 212),
    Offset(118, 210),
    Offset(119, 209),
    Offset(119, 210),
    Offset(119, 214),
    Offset(117, 213),
    Offset(117, 213),
    Offset(117, 207),
    Offset(118, 204),
  ]);

  const CharacterSheet(this.name, this.standingHeight, this.anchors);

  final String name;
  final double standingHeight;
  final List<Offset> anchors;

  AssetImage get asset => AssetImage('assets/images/platformer/$name.webp');
}

/// Uses Flutter's image cache. All patrolling enemies share a single decoded
/// atlas and the game ticker is the only animation clock.
class CharacterSprite extends StatefulWidget {
  const CharacterSprite({
    super.key,
    required this.sheet,
    required this.size,
    required this.frame,
    required this.facingLeft,
    this.grounded = true,
    this.lift = 0,
    this.lean = 0,
    this.opacity = 1,
    this.impactAge = 1,
    this.powered = false,
  }) : assert(frame >= 0 && frame < 16);

  final CharacterSheet sheet;
  final Size size;
  final int frame;
  final bool facingLeft;
  final bool grounded;
  final double lift;
  final double lean;
  final double opacity;
  final double impactAge;
  final bool powered;

  @override
  State<CharacterSprite> createState() => _CharacterSpriteState();
}

class _CharacterSpriteState extends State<CharacterSprite> {
  late final _listener = ImageStreamListener(_onImage, onError: _onError);
  late ImageStream _stream;
  ImageInfo? _info;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sheet != oldWidget.sheet) {
      _release();
      _listen();
    }
  }

  void _listen() {
    _failed = false;
    _stream = widget.sheet.asset.resolve(ImageConfiguration.empty);
    _stream.addListener(_listener);
  }

  void _onImage(ImageInfo info, bool synchronous) {
    _info?.dispose();
    _info = info;
    if (!synchronous) setState(() {});
  }

  void _onError(Object error, StackTrace? stack) {
    debugPrint('Unable to load ${widget.sheet.name} sprite sheet: $error');
    if (mounted) setState(() => _failed = true);
  }

  void _release() {
    _stream.removeListener(_listener);
    _info?.dispose();
    _info = null;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _info?.image;
    if (image != null) return CustomPaint(size: widget.size, painter: _CharacterPainter(image, widget));
    return SizedBox.fromSize(
      size: widget.size,
      child: _failed
          ? FittedBox(
              child: Icon(widget.sheet != CharacterSheet.turtle ? Icons.hiking : Icons.pets, color: Colors.white),
            )
          : null,
    );
  }
}

class _CharacterPainter extends CustomPainter {
  const _CharacterPainter(this.image, this.sprite);

  final ui.Image image;
  final CharacterSprite sprite;

  // Suppress the faint transparent fringe at the edges of the generated frames.
  static const _matte = ColorFilter.matrix([1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.12, -25]);

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final scale = h / sprite.sheet.standingHeight;
    final anchor = sprite.sheet.anchors[sprite.frame];
    final cell = image.width / 4;
    final src = Rect.fromLTWH(sprite.frame % 4 * cell, sprite.frame ~/ 4 * cell, cell, cell);
    final dst = Rect.fromLTWH(-anchor.dx * scale, -anchor.dy * scale, 240 * scale, 240 * scale);
    final isHero = sprite.sheet != CharacterSheet.turtle;
    canvas.save();
    canvas.translate(size.width / 2, h);
    if (sprite.facingLeft) canvas.scale(-1, 1);

    if (sprite.grounded) {
      final shadow = Rect.fromCenter(center: Offset.zero, width: h * (isHero ? .65 : 1), height: h * .12);
      canvas.drawOval(shadow, Paint()..color = const Color(0xFF351D15).withValues(alpha: .25 * sprite.opacity));
    }
    if (sprite.impactAge < .28) _impact(canvas, h, isHero);
    canvas.translate(0, -sprite.lift * h);
    canvas.rotate(sprite.lean);
    if (sprite.powered) {
      final center = Offset(0, -h * .48);
      final glow = Paint()..shader = ui.Gradient.radial(center, h * .62, const [Color(0xB2FFE462), Color(0x00FFB732)]);
      canvas.drawCircle(center, h * .62, glow);
    }
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = _matte
      ..color = Colors.white.withValues(alpha: sprite.opacity);
    // Leave a one-pixel gutter to avoid sampling the neighbouring pose.
    canvas.drawImageRect(image, src.deflate(1), dst.deflate(dst.width / cell), paint);
    canvas.restore();
  }

  void _impact(Canvas canvas, double h, bool isHero) {
    final t = sprite.impactAge / .28;
    final paint = Paint();
    for (var i = 0; i < 6; i++) {
      final side = i.isEven ? -1 : 1;
      final layer = i ~/ 2;
      final x = side * h * (.17 + (.44 + layer * .11) * t);
      final arc = math.sin(t * math.pi) * (.14 + layer * .08);
      if (isHero) {
        paint.color = const Color(0xFFFFEDBF).withValues(alpha: .74 * (1 - t));
        canvas.drawCircle(Offset(x, -arc * h * .55), h * (.036 + layer * .014) * (1 - t), paint);
      } else {
        final y = -h * (.78 + arc);
        final radius = h * .13 * (1 - t);
        paint
          ..strokeCap = StrokeCap.round
          ..strokeWidth = radius * .52
          ..color = const Color(0xFFFFE669).withValues(alpha: 1 - t);
        canvas.drawLine(Offset(x - radius, y), Offset(x + radius, y), paint);
        canvas.drawLine(Offset(x, y - radius), Offset(x, y + radius), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CharacterPainter old) =>
      old.image != image ||
      old.sprite.sheet != sprite.sheet ||
      old.sprite.frame != sprite.frame ||
      old.sprite.facingLeft != sprite.facingLeft ||
      old.sprite.grounded != sprite.grounded ||
      old.sprite.lift != sprite.lift ||
      old.sprite.lean != sprite.lean ||
      old.sprite.opacity != sprite.opacity ||
      old.sprite.impactAge != sprite.impactAge ||
      old.sprite.powered != sprite.powered;
}
