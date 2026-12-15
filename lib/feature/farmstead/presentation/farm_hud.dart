import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/buttons/clay_button.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_engine.dart';
import 'farm_cubit.dart';
import 'farm_sheets.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmHud extends StatelessWidget {
  const FarmHud({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<FarmCubit, int>(
    builder: (context, _) {
      final c = context.read<FarmCubit>(), e = c.engine;
      if (e == null) return const SizedBox(height: 110);
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        decoration: const BoxDecoration(color: farmCream),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    farmText('level', args: {'n': '${e.level.id}'}),
                    style: const TextStyle(color: farmInk, fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  farmTime(e.elapsed),
                  style: const TextStyle(color: farmGreen, fontWeight: FontWeight.w800),
                ),
                IconButton(
                  tooltip: farmText('pause'),
                  onPressed: c.pause,
                  icon: const Icon(Icons.pause_circle_filled, color: farmGreen, size: 30),
                ),
              ],
            ),
            Row(
              children: [
                _chip(Icons.monetization_on_rounded, '${e.coins}'),
                const SizedBox(width: 8),
                _chip(Icons.water_drop, '${e.water}/${FarmBalance.wellCapacity[e.wellTier]}'),
                const SizedBox(width: 8),
                Expanded(child: _chip(Icons.warehouse_rounded, '${e.used}+${e.reserved}/${e.capacity}')),
              ],
            ),
            const SizedBox(height: 7),
            ...e.level.goals.map((g) => GoalRow(goal: g, value: e.progress(g))),
            if (c.saveError)
              TextButton(
                onPressed: () => c.save(),
                child: Text(farmText('saveError'), style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      );
    },
  );
  Widget _chip(IconData icon, String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(color: const Color(0xffe7ecda), borderRadius: BorderRadius.circular(12)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: farmGreen, size: 18),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: farmInk, fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class FarmToolbar extends StatelessWidget {
  const FarmToolbar({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<FarmCubit, int>(
    builder: (context, _) {
      final c = context.read<FarmCubit>(), e = c.engine;
      return Container(
        color: farmCream,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              e?.message.isNotEmpty == true
                  ? farmText(e!.message)
                  : e?.manifest != null
                  ? farmText('returnIn', args: {'n': '${e!.tripLeft.ceil()}'})
                  : farmText('tapHint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: e?.message.isNotEmpty == true ? Colors.deepOrange : farmGreen, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _tool(
                  e != null && e.refillLeft > 0 ? '${e.refillLeft.ceil()}s' : farmText('well'),
                  Icons.water_drop,
                  () => c.action((e) => e.refill()),
                ),
                _tool(farmText('market'), Icons.local_shipping, () => showFarmSheet(context, 'warehouse')),
                _tool(farmText('shop'), Icons.pets, () => showFarmSheet(context, 'shop')),
                _tool(farmText('upgrades'), Icons.upgrade, () => showFarmSheet(context, 'upgrades')),
                _tool(farmText('helpShort'), Icons.help_outline, c.showHelp),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _tool(String label, IconData icon, VoidCallback tap) => Expanded(
    child: Tooltip(
      message: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: label,
            button: true,
            child: ClayIconButton(icon: icon, onTap: tap, color: farmGreen, size: 48, iconSize: 23),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: farmInk, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
