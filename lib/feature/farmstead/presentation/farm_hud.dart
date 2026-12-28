import 'package:easy_localization/easy_localization.dart';
import '../../../core/ads/admob_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/buttons/clay_button.dart';
import '../domain/farm_balance.dart';
import 'farm_cubit.dart';
import 'farm_sheets.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';
import 'farm_responsive.dart';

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
                  child: FarmLabelValue(
                    label: Text(
                      farmText('level', args: {'n': '${e.level.id}'}),
                      style: const TextStyle(color: farmInk, fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                    value: Text(
                      farmTime(e.elapsed),
                      style: const TextStyle(color: farmGreen, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                if ((AdMobConfig.enabled || AdMobConfig.rewardedInterstitialId != null) &&
                    (e.counters['rewardedBonus'] ?? 0) == 0)
                  IconButton(
                    tooltip: 'sudokuUi.gifts'.tr(),
                    onPressed: () => showFarmSheet(context, 'gifts'),
                    icon: const Icon(Icons.card_giftcard_rounded, color: Color(0xffa96518)),
                  ),
                IconButton(
                  tooltip: farmText('pause'),
                  onPressed: c.pause,
                  icon: const Icon(Icons.pause_circle_filled, color: farmGreen, size: 30),
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final minWidth = 40 + MediaQuery.textScalerOf(context).scale(12) * 6;
                final columns = ((constraints.maxWidth + 8) / (minWidth + 8)).floor().clamp(1, 3);
                final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: width,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(e.runId),
                        tween: Tween(begin: e.coins.toDouble(), end: e.coins.toDouble()),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (_, amount, _) => _chip(Icons.monetization_on_rounded, '${amount.round()}'),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _chip(Icons.local_shipping, '${e.cargoUsed}/${FarmBalance.truckCapacity[e.truckTier]}'),
                    ),
                    SizedBox(
                      width: width,
                      child: _chip(Icons.warehouse_rounded, '${e.used}+${e.reserved}/${e.capacity}'),
                    ),
                  ],
                );
              },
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
                  : e != null && e.water <= 2 && e.refillLeft == 0
                  ? farmText('lowWaterHint')
                  : e?.manifest != null
                  ? farmText('returnIn', args: {'n': '${e!.tripLeft.ceil()}'})
                  : farmText('tapHint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: e?.message.isNotEmpty == true ? Colors.deepOrange : farmGreen, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _tool(farmText('market'), Icons.local_shipping, () => showFarmSheet(context, 'warehouse')),
                _tool(farmText('shop'), Icons.pets, () => showFarmSheet(context, 'shop')),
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
            textAlign: TextAlign.center,
            style: const TextStyle(color: farmInk, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
