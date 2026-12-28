import 'package:easy_localization/easy_localization.dart';
import 'farm_gifts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_types.dart';
import 'farm_cubit.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';
import 'farm_shop_card.dart';
import 'farm_market_panel.dart';
import 'farm_upgrade_preview.dart';

Future<void> showFarmSheet(BuildContext context, String kind, {int? building}) async {
  final cubit = context.read<FarmCubit>(), e = cubit.engine;
  if (e == null || !e.playing) return;
  cubit.pause();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: farmCream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: FarmSheet(kind: kind, building: building),
    ),
  );
  if (!cubit.isClosed && !cubit.inMenu && cubit.engine?.status == FarmStatus.paused) cubit.resume();
}

class FarmSheet extends StatefulWidget {
  const FarmSheet({super.key, required this.kind, this.building});
  final String kind;
  final int? building;
  @override
  State<FarmSheet> createState() => _FarmSheetState();
}

class _FarmSheetState extends State<FarmSheet> {
  void _act(void Function(FarmEngine) cmd) {
    final c = context.read<FarmCubit>();
    c.panelAction(cmd);
    setState(() {});
    if (c.engine?.status == FarmStatus.completed || c.engine?.status == FarmStatus.failed) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<FarmCubit, int>(
    builder: (context, _) {
      final c = context.read<FarmCubit>(), e = c.engine!;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.kind == 'gifts' ? 'sudokuUi.gifts'.tr() : farmText(widget.kind),
                      style: const TextStyle(color: farmInk, fontSize: 23, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: farmText('close'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: farmInk),
                  ),
                ],
              ),
              Text(
                farmText('balance', args: {'n': '${e.coins}'}),
                style: const TextStyle(color: farmGreen, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (widget.kind == 'gifts') const FarmGifts(),
              if (widget.kind == 'shop')
                ...AnimalKind.values
                    .where((a) => a != AnimalKind.bear)
                    .map((a) => FarmShopCard(kind: a, engine: e, onBuy: () => _act((e) => e.buy(a)))),
              if (widget.kind == 'shop') Text(farmText('shopUnlock'), style: const TextStyle(color: farmInk)),
              if (widget.kind == 'upgrades')
                ...[0, 1, 2].where((i) => widget.building == null || widget.building == i).map((i) {
                  final t = [e.wellTier, e.warehouseTier, e.truckTier][i], key = ['well', 'warehouse', 'truck'][i];
                  final value = i == 0
                      ? '${FarmBalance.wellCapacity[t]} → ${FarmBalance.wellCapacity[(t + 1).clamp(0, 2)]}'
                      : i == 1
                      ? '${FarmBalance.capacity[t]} → ${FarmBalance.capacity[(t + 1).clamp(0, 2)]}'
                      : '${FarmBalance.truckCapacity[t]} → ${FarmBalance.truckCapacity[(t + 1).clamp(0, 2)]} · ${FarmBalance.tripSeconds[(t + 1).clamp(0, 2)].toInt()}s';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FarmUpgradePreview(building: i, tier: t),
                        Text('${farmText(key)} · $value', style: const TextStyle(color: farmInk)),
                        const SizedBox(height: 7),
                        FarmButton(
                          label: t == 2
                              ? farmText('maxUpgrade')
                              : '${farmText('upgrade')} · ${FarmBalance.upgradeCosts[i][t]}',
                          enabled: e.canAffordUpgrade(i),
                          onTap: () => _act((e) => e.upgrade(i)),
                        ),
                      ],
                    ),
                  );
                }),
              if (widget.kind == 'warehouse') FarmMarketPanel(engine: e),
              if (e.message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(farmText(e.message), style: const TextStyle(color: Colors.deepOrange)),
                ),
              const SizedBox(height: 16),
              FarmButton(label: farmText('close'), color: const Color(0xff889c8f), onTap: () => Navigator.pop(context)),
            ],
          ),
        ),
      );
    },
  );
}
