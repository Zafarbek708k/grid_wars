import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:grid_wars/feature/platformer/domain/entities/player_model.dart';

class PlayerWidget extends StatelessWidget {
  const PlayerWidget({
    super.key,
    required this.player,
    required this.animationTime,
  });

  final PlayerModel player;
  final double animationTime;

  @override
  Widget build(BuildContext context) {
    final bool airborne = player.isJumping || !player.isGrounded;
    final double cycle = player.isMoving ? math.sin(animationTime * 13) : 0;
    final double squash = !airborne && player.velocityY.abs() < 1
        ? math.sin(animationTime * 7).abs() * .025
        : 0;
    final double opacity =
        player.isInvulnerable && (animationTime * 14).floor().isEven ? .38 : 1;
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        alignment: Alignment.center,
        scaleX: player.direction == PlayerDirection.left ? -1.0 : 1.0,
        scaleY: 1.0 - squash,
        child: CustomPaint(
          size: Size(player.width, player.height),
          painter: _PlayerPainter(
            isBig: player.isBig,
            isMoving: player.isMoving,
            airborne: airborne,
            cycle: cycle,
          ),
        ),
      ),
    );
  }
}

class _PlayerPainter extends CustomPainter {
  const _PlayerPainter({
    required this.isBig,
    required this.isMoving,
    required this.airborne,
    required this.cycle,
  });

  final bool isBig;
  final bool isMoving;
  final bool airborne;
  final double cycle;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double unit = w / 40;
    final Paint paint = Paint()..isAntiAlias = true;
    final double legSwing = airborne ? 0 : cycle * 3 * unit;
    final double armSwing = airborne ? 4 * unit : cycle * 2.4 * unit;

    paint.color = const Color(0x30000000);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h - 1),
        width: w * .78,
        height: 5 * unit,
      ),
      paint,
    );
    paint.color = const Color(0xff633817);
    _limb(
      canvas,
      paint,
      Offset(w * .35, h * .77),
      Offset(w * .28 - legSwing, h * .96),
    );
    _limb(
      canvas,
      paint,
      Offset(w * .65, h * .77),
      Offset(w * .72 + legSwing, h * .96),
    );
    paint.color = const Color(0xff8c522c);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .25 - legSwing, h * .97),
        width: w * .34,
        height: 5 * unit,
      ),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .75 + legSwing, h * .97),
        width: w * .34,
        height: 5 * unit,
      ),
      paint,
    );

    paint.shader = const LinearGradient(
      colors: [Color(0xff4289e5), Color(0xff123d9b)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(w * .2, h * .42, w * .6, h * .42));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .2, h * .42, w * .6, h * .42),
        Radius.circular(5 * unit),
      ),
      paint,
    );
    paint.shader = null;
    paint.color = const Color(0xffed302c);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .1, h * .43, w * .18, h * .27),
        Radius.circular(4 * unit),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .72, h * .43, w * .18, h * .27),
        Radius.circular(4 * unit),
      ),
      paint,
    );
    _limb(
      canvas,
      paint,
      Offset(w * .21, h * .48),
      Offset(w * .06, h * .58 + armSwing),
    );
    _limb(
      canvas,
      paint,
      Offset(w * .79, h * .48),
      Offset(w * .94, h * .58 - armSwing),
    );
    paint.color = const Color(0xffffc48f);
    canvas.drawCircle(Offset(w * .05, h * .6 + armSwing), 3 * unit, paint);
    canvas.drawCircle(Offset(w * .95, h * .6 - armSwing), 3 * unit, paint);

    paint.color = const Color(0xffffc48f);
    canvas.drawOval(Rect.fromLTWH(w * .23, h * .13, w * .54, h * .4), paint);
    paint.color = const Color(0xff3f2418);
    canvas.drawOval(Rect.fromLTWH(w * .22, h * .06, w * .56, h * .2), paint);
    paint.color = const Color(0xffe52e2d);
    canvas.drawOval(Rect.fromLTWH(w * .12, h * .03, w * .7, h * .19), paint);
    paint.color = Colors.white;
    canvas.drawCircle(Offset(w * .52, h * .13), 4 * unit, paint);
    final TextPainter emblem = TextPainter(
      text: const TextSpan(
        text: 'M',
        style: TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w900,
          color: Color(0xffe52e2d),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    emblem.paint(
      canvas,
      Offset(w * .52 - emblem.width / 2, h * .13 - emblem.height / 2),
    );
    paint.color = const Color(0xff1f1714);
    canvas.drawOval(Rect.fromLTWH(w * .43, h * .38, w * .32, 4 * unit), paint);
    paint.color = const Color(0xff37251d);
    canvas.drawCircle(Offset(w * .4, h * .31), 1.2 * unit, paint);
    canvas.drawCircle(Offset(w * .61, h * .31), 1.2 * unit, paint);
    paint.color = const Color(0xffffd35f);
    canvas.drawCircle(Offset(w * .37, h * .48), 2 * unit, paint);
    canvas.drawCircle(Offset(w * .63, h * .48), 2 * unit, paint);
  }

  void _limb(Canvas canvas, Paint paint, Offset from, Offset to) {
    paint
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, paint);
  }

  @override
  bool shouldRepaint(covariant _PlayerPainter oldDelegate) =>
      oldDelegate.cycle != cycle ||
      oldDelegate.airborne != airborne ||
      oldDelegate.isMoving != isMoving ||
      oldDelegate.isBig != isBig;
}
