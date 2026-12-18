import 'package:flutter/material.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_types.dart';
import 'farm_animal_portrait.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmShopCard extends StatelessWidget {
  const FarmShopCard({super.key, required this.kind, required this.engine, required this.onBuy});
  final AnimalKind kind;
  final FarmEngine engine;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final cost = FarmBalance.buy[kind.index];
    final locked = engine.level.id < FarmBalance.unlock(kind);
    final owned = engine.animals.where((a) => a.kind == kind).length;
    final limit = kind.index < 3 ? engine.animals.where((a) => a.producer).length >= 12 : owned >= 2;
    final affordable = engine.coins >= cost;
    final enabled = !locked && !limit && affordable;
    final role = farmText('roles.${kind.name}');
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xffedf1de)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xffcfdbc0)),
        boxShadow: const [BoxShadow(color: Color(0x1872593e), offset: Offset(0, 5), blurRadius: 10)],
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final portrait = Container(
                decoration: BoxDecoration(color: const Color(0xffe5ecd8), borderRadius: BorderRadius.circular(20)),
                child: FarmAnimalPortrait(kind: kind, size: 88),
              );
              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    animalName(kind),
                    style: const TextStyle(color: farmInk, fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(role, style: const TextStyle(color: farmGreen, fontSize: 12, height: 1.4)),
                  const SizedBox(height: 7),
                  Text(
                    farmText('ownedCount', args: {'n': '$owned'}),
                    style: const TextStyle(color: farmInk, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              );
              if (constraints.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(19) > 25) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: portrait),
                    const SizedBox(height: 10),
                    details,
                  ],
                );
              }
              return Row(
                children: [
                  portrait,
                  const SizedBox(width: 14),
                  Expanded(child: details),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FarmButton(
            label: locked
                ? farmText('unlockAt', args: {'n': '${FarmBalance.unlock(kind)}'})
                : limit
                ? farmText('animalLimit')
                : '${farmText('buyAnimal')} · $cost',
            icon: locked ? Icons.lock_outline_rounded : Icons.add_shopping_cart_rounded,
            enabled: enabled,
            onTap: onBuy,
          ),
          if (!locked && !limit && !affordable)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                farmText('missingCoins', args: {'n': '${cost - engine.coins}'}),
                style: const TextStyle(color: Color(0xffad643e), fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
