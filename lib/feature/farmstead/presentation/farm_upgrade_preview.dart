import 'package:flutter/material.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_levels.dart';
import '../game/farm_buildings.dart';

/// Preview uses an isolated display model and never mutates the active run.
class FarmUpgradePreview extends StatelessWidget {
  const FarmUpgradePreview({super.key, required this.building, required this.tier});
  final int building, tier;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 94,
    child: Row(
      children: [
        Expanded(
          child: CustomPaint(painter: _BuildingPreview(building, tier), child: const SizedBox.expand()),
        ),
        if (tier < 2) ...[
          const Icon(Icons.arrow_forward_rounded, color: Color(0xff43846c)),
          Expanded(
            child: CustomPaint(painter: _BuildingPreview(building, tier + 1), child: const SizedBox.expand()),
          ),
        ],
      ],
    ),
  );
}

class _BuildingPreview extends CustomPainter {
  _BuildingPreview(this.building, this.tier);
  final int building, tier;
  // Three display models cover every building's tier and survive UI rebuilds.
  static final _models = List.generate(
    3,
    (tier) => FarmEngine(FarmLevel.byId(1))
      ..wellTier = tier
      ..warehouseTier = tier
      ..truckTier = tier,
  );
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) return;
    final scale = (size.width / 116).clamp(0.0, size.height / 86);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate((size.width - 116 * scale) / 2, 4);
    canvas.scale(scale);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 116, 82));
    canvas.translate(-[0.0, 122.0, 244.0][building], 0);
    FarmBuildings.draw(canvas, _models[tier], 0, reduceMotion: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BuildingPreview oldDelegate) => oldDelegate.building != building || oldDelegate.tier != tier;
}
