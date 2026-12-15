import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_types.dart';
import 'farm_cubit.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';
import 'farm_animal_portrait.dart';

Future<void> showFarmSheet(BuildContext context, String kind) async {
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
      child: FarmSheet(kind: kind),
    ),
  );
  if (!cubit.isClosed && !cubit.inMenu && cubit.engine?.status == FarmStatus.paused) cubit.resume();
}

class FarmSheet extends StatefulWidget {
  const FarmSheet({super.key, required this.kind});
  final String kind;
  @override
  State<FarmSheet> createState() => _FarmSheetState();
}

class _FarmSheetState extends State<FarmSheet> {
  final Map<ProductKind, int> _goods = {};
  final Set<int> _animals = {};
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
      final volume =
          _goods.entries.fold(0, (n, g) => n + g.value * FarmBalance.volumes[g.key.index]) + _animals.length * 3;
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
                      farmText(widget.kind),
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
              if (widget.kind == 'shop')
                ...AnimalKind.values
                    .where((a) => a != AnimalKind.bear)
                    .map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            FarmAnimalPortrait(kind: a),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FarmButton(
                                label: '${animalName(a)} · ${FarmBalance.buy[a.index]}',
                                enabled: e.level.id >= FarmBalance.unlock(a),
                                onTap: () => _act((e) => e.buy(a)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              if (widget.kind == 'shop') Text(farmText('shopUnlock'), style: const TextStyle(color: farmInk)),
              if (widget.kind == 'upgrades')
                ...[0, 1, 2].map((i) {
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
                        Text('${farmText(key)} · $value', style: const TextStyle(color: farmInk)),
                        const SizedBox(height: 7),
                        FarmButton(
                          label: t == 2
                              ? farmText('maxUpgrade')
                              : '${farmText('upgrade')} · ${FarmBalance.upgradeCosts[i][t]}',
                          enabled: t < 2,
                          onTap: () => _act((e) => e.upgrade(i)),
                        ),
                      ],
                    ),
                  );
                }),
              if (widget.kind == 'warehouse') ...[
                Text(
                  farmText('storage', args: {'used': '${e.used}', 'reserved': '${e.reserved}', 'max': '${e.capacity}'}),
                  style: const TextStyle(color: farmInk),
                ),
                const SizedBox(height: 8),
                ...ProductKind.values.map((p) => _goodsRow(p, e)),
                const Divider(),
                Text(
                  farmText('sellAnimals'),
                  style: const TextStyle(color: farmInk, fontWeight: FontWeight.w800),
                ),
                ...e.animals
                    .where((a) => a.kind != AnimalKind.bear)
                    .map(
                      (a) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: farmGreen,
                        secondary: FarmAnimalPortrait(kind: a.kind, size: 44),
                        value: _animals.contains(a.id),
                        title: Text('${animalName(a.kind)} #${a.id}', style: const TextStyle(color: farmInk)),
                        subtitle: Text(
                          '${FarmBalance.sellAnimal[a.kind.index]} · ${farmText('volume', args: {'n': '3'})}',
                          style: const TextStyle(color: farmGreen),
                        ),
                        onChanged: (v) => setState(() => v == true ? _animals.add(a.id) : _animals.remove(a.id)),
                      ),
                    ),
                Text(
                  farmText('cargo', args: {'used': '$volume', 'max': '${FarmBalance.truckCapacity[e.truckTier]}'}),
                  style: const TextStyle(color: farmInk),
                ),
                const SizedBox(height: 10),
                FarmButton(
                  label: e.manifest == null
                      ? farmText('dispatch')
                      : farmText('returnIn', args: {'n': '${e.tripLeft.ceil()}'}),
                  icon: Icons.local_shipping,
                  enabled: e.manifest == null,
                  onTap: () async {
                    if (_animals.isNotEmpty) {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: Text(farmText('sellAnimals')),
                          content: Text(farmText('confirmSale')),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(farmText('cancel'))),
                            TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(farmText('sell'))),
                          ],
                        ),
                      );
                      if (ok != true || !context.mounted) return;
                    }
                    var sent = false;
                    _act((e) {
                      sent = e.dispatch(_goods, _animals.toList());
                    });
                    if (sent && context.mounted) Navigator.pop(context);
                  },
                ),
              ],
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
  Widget _goodsRow(ProductKind p, FarmEngine e) => Row(
    children: [
      Icon(productIcon(p), color: farmGreen, size: 22),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          '${productName(p)} ×${e.inventory[p]}\n${FarmBalance.prices[p.index]} · ${farmText('volume', args: {'n': '${FarmBalance.volumes[p.index]}'})}',
          style: const TextStyle(color: farmInk, fontSize: 13),
        ),
      ),
      IconButton(
        onPressed: () => setState(() => _goods[p] = ((_goods[p] ?? 0) - 1).clamp(0, e.inventory[p]!)),
        icon: const Icon(Icons.remove_circle_outline, color: farmGreen),
      ),
      Text('${_goods[p] ?? 0}', style: const TextStyle(color: farmInk)),
      IconButton(
        onPressed: () => setState(() => _goods[p] = ((_goods[p] ?? 0) + 1).clamp(0, e.inventory[p]!)),
        icon: const Icon(Icons.add_circle_outline, color: farmGreen),
      ),
    ],
  );
}
