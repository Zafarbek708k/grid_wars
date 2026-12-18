import 'package:flutter/material.dart';
import '../domain/farm_cargo.dart';
import '../domain/farm_engine.dart';
import '../game/farm_buildings.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmCargoPreview extends StatelessWidget {
  const FarmCargoPreview({super.key, required this.engine, required this.cargo});
  final FarmEngine engine;
  final FarmCargo cargo;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xffe2f0d6), Color(0xffffedc6)]),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x1872593e), offset: Offset(0, 4), blurRadius: 8)],
    ),
    child: Column(
      children: [
        Text(
          farmText(engine.manifest == null ? 'loadingTruck' : 'truckBusy'),
          style: const TextStyle(color: farmInk, fontSize: 18, fontWeight: FontWeight.w900),
        ),
        SizedBox(
          height: 142,
          width: double.infinity,
          child: CustomPaint(painter: _CargoPainter(engine, cargo)),
        ),
        if (cargo.isEmpty)
          Text(farmText('emptyLoad'), style: const TextStyle(color: farmGreen))
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final entry in cargo.goods.entries) _tag('${productName(entry.key)} ×${entry.value}'),
              for (final kind in cargo.animals.toSet())
                _tag('${animalName(kind)} ×${cargo.animals.where((a) => a == kind).length}'),
            ],
          ),
        const SizedBox(height: 10),
        Text(
          farmText('saleEstimate', args: {'n': '${cargo.revenue}'}),
          textAlign: TextAlign.center,
          style: const TextStyle(color: farmInk, fontWeight: FontWeight.w900, fontSize: 17),
        ),
        Text(
          farmText('paidOnReturn'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: farmGreen, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _tag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(10)),
    child: Text(
      label,
      style: const TextStyle(color: farmInk, fontWeight: FontWeight.w700),
    ),
  );
}

class _CargoPainter extends CustomPainter {
  _CargoPainter(this.engine, this.cargo);
  final FarmEngine engine;
  final FarmCargo cargo;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) return;
    final scale = (size.width / 118).clamp(0.0, size.height / 80);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate((size.width - 118 * scale) / 2, (size.height - 80 * scale) / 2);
    canvas.scale(scale);
    canvas.translate(-242, 0);
    FarmBuildings.truck(canvas, engine, cargo: cargo, parked: true);
    canvas.restore();
  }

  // Engine is mutable; the panel rebuilds after each cargo/engine revision.
  @override
  bool shouldRepaint(_CargoPainter oldDelegate) => true;
}
