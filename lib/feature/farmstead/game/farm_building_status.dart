import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_balance.dart';
import '../presentation/farm_strings.dart';

/// Three labels stay in the same coordinates as the buildings' tap regions.
class FarmBuildingStatus {
  final Map<int, (String, TextPainter)> _labels = {};
  void render(Canvas canvas, FarmEngine e) {
    final waterMax = FarmBalance.wellCapacity[e.wellTier];
    final filling = e.refillLeft > 0;
    final low = e.water <= 2 && !filling;
    final waterLabel = filling
        ? '${e.water}/$waterMax · ${e.refillLeft.ceil()}s'
        : '${e.water}/$waterMax · ${low ? '!' : '+'}';
    final cargoMax = FarmBalance.truckCapacity[e.truckTier];
    _draw(
      canvas,
      0,
      7,
      98,
      waterLabel,
      filling ? 1 - e.refillLeft / 3 : e.water / waterMax,
      low ? const Color(0xffc94f39) : const Color(0xff328da8),
    );
    _draw(
      canvas,
      1,
      125,
      111,
      '${e.used}+${e.reserved}/${e.capacity}',
      (e.used + e.reserved) / e.capacity,
      e.free <= 0 ? const Color(0xffc94f39) : const Color(0xff508461),
    );
    _draw(
      canvas,
      2,
      247,
      106,
      '${e.cargoUsed}/$cargoMax${e.manifest == null ? '' : ' · ${e.tripLeft.ceil()}s'}',
      e.cargoUsed / cargoMax,
      const Color(0xff9b713d),
    );
    if (low || filling) {
      _label(
        canvas,
        3,
        56,
        3,
        filling ? farmText('drawingWater') : farmText('lowWater'),
        low ? const Color(0xff9f3325) : const Color(0xff235b72),
        8,
      );
    }
  }

  void _draw(Canvas c, int key, double x, double width, String label, double amount, Color color) {
    final rect = Rect.fromLTWH(x, 78, width, 21);
    c.drawRRect(
      RRect.fromRectAndRadius(rect.shift(const Offset(0, 2)), const Radius.circular(6)),
      Paint()..color = const Color(0x403b503b),
    );
    c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), Paint()..color = const Color(0xfffff7e5));
    _label(c, key, x + width / 2, 79, label, const Color(0xff263f39), 10);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 5, 95, width - 10, 3), const Radius.circular(2)),
      Paint()..color = const Color(0xffdbdfd0),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 5, 95, (width - 10) * amount.clamp(0, 1), 3), const Radius.circular(2)),
      Paint()..color = color,
    );
  }

  void _label(Canvas c, int key, double x, double y, String text, Color color, double size) {
    final signature = '$text/$color/$size';
    if (_labels[key]?.$1 != signature) {
      _labels[key]?.$2.dispose();
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w800),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: 105);
      _labels[key] = (signature, painter);
    }
    final painter = _labels[key]!.$2;
    painter.paint(c, Offset(x - painter.width / 2, y));
  }

  void dispose() {
    for (final entry in _labels.values) {
      entry.$2.dispose();
    }
    _labels.clear();
  }
}
