import 'package:flutter/material.dart';

class TurtleModel {
  TurtleModel({
    required this.id,
    required this.x,
    required this.y,
    this.width = 42,
    this.height = 38,
    double? patrolStart,
    double? patrolEnd,
    this.speed = 46,
  }) : patrolStart = patrolStart ?? x - 80,
       patrolEnd = patrolEnd ?? x + 80;

  final String id;
  double x;
  final double y;
  final double width;
  final double height;
  final double patrolStart;
  final double patrolEnd;
  final double speed;
  double direction = -1;
  bool defeated = false;

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  void update(double dt) {
    if (defeated) return;
    x += direction * speed * dt;
    if (x <= patrolStart) {
      x = patrolStart;
      direction = 1;
    } else if (x + width >= patrolEnd) {
      x = patrolEnd - width;
      direction = -1;
    }
  }
}
