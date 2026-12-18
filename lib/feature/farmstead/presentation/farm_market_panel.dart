import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_cargo.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_types.dart';
import 'farm_animal_portrait.dart';
import 'farm_capacity_card.dart';
import 'farm_cargo_preview.dart';
import 'farm_cubit.dart';
import 'farm_product_load_card.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmMarketPanel extends StatefulWidget {
  const FarmMarketPanel({super.key, required this.engine});
  final FarmEngine engine;
  @override
  State<FarmMarketPanel> createState() => _FarmMarketPanelState();
}

class _FarmMarketPanelState extends State<FarmMarketPanel> {
  final Map<ProductKind, int> _goods = {};
  final Set<int> _animals = {};
  bool _sending = false;
  FarmCargo get _draft =>
      FarmCargo(_goods, widget.engine.animals.where((a) => _animals.contains(a.id)).map((a) => a.kind));
  bool _available(FarmAnimal a) =>
      a.kind != AnimalKind.bear && a.carrying == null && !(a.kind == AnimalKind.dog && a.target != null);

  void _fill() {
    final e = widget.engine;
    var remaining = FarmBalance.truckCapacity[e.truckTier] - _draft.volume;
    setState(() {
      for (final kind in ProductKind.values) {
        final current = _goods[kind] ?? 0;
        final added = math.min(e.inventory[kind]! - current, remaining ~/ FarmBalance.volumes[kind.index]);
        _goods[kind] = current + added;
        remaining -= added * FarmBalance.volumes[kind.index];
      }
    });
  }

  Future<void> _dispatch() async {
    if (_sending || widget.engine.manifest != null) return;
    setState(() => _sending = true);
    try {
      if (_animals.isNotEmpty) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(farmText('sellAnimals')),
            content: Text(farmText('confirmSale')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(farmText('cancel'))),
              TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(farmText('sell'))),
            ],
          ),
        );
        if (ok != true || !mounted) return;
      }
      if (!mounted) return;
      var sent = false;
      context.read<FarmCubit>().panelAction((e) => sent = e.dispatch(_goods, _animals.toList()));
      if (sent && mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final away = e.manifest != null;
    final cargo = away ? FarmCargo.fromManifest(e.manifest!) : _draft;
    final capacity = FarmBalance.truckCapacity[e.truckTier];
    final remaining = math.max(0, capacity - cargo.volume);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FarmCargoPreview(engine: e, cargo: cargo),
        FarmCapacityCard(
          title: farmText('truck'),
          icon: Icons.local_shipping_rounded,
          used: cargo.volume,
          capacity: capacity,
          subtitle: away
              ? farmText('returnIn', args: {'n': '${e.tripLeft.ceil()}'})
              : farmText('freeCargo', args: {'n': '$remaining'}),
        ),
        FarmCapacityCard(title: farmText('warehouseShort'), used: e.used, reserved: e.reserved, capacity: e.capacity),
        if (away) ...[
          Text(
            farmText('cargoOnRoad'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: farmGreen),
          ),
        ] else ...[
          Wrap(
            spacing: 10,
            children: [
              TextButton.icon(
                onPressed: remaining > 0 && !_sending ? _fill : null,
                icon: const Icon(Icons.playlist_add),
                label: Text(farmText('fillTruck')),
              ),
              TextButton.icon(
                onPressed: !cargo.isEmpty && !_sending
                    ? () => setState(() {
                        _goods.clear();
                        _animals.clear();
                      })
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                label: Text(farmText('clearCargo')),
              ),
            ],
          ),
          IgnorePointer(
            ignoring: _sending,
            child: Column(
              children: [
                for (final kind in ProductKind.values)
                  FarmProductLoadCard(
                    kind: kind,
                    stock: e.inventory[kind]!,
                    count: _goods[kind] ?? 0,
                    maximum: math.min(
                      e.inventory[kind]!,
                      (_goods[kind] ?? 0) + remaining ~/ FarmBalance.volumes[kind.index],
                    ),
                    onChanged: (count) => setState(() => _goods[kind] = count),
                  ),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    farmText('sellAnimals'),
                    style: const TextStyle(color: farmInk, fontWeight: FontWeight.w800),
                  ),
                  children: [
                    for (final a in e.animals.where((a) => a.kind != AnimalKind.bear))
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: farmGreen,
                        secondary: FarmAnimalPortrait(kind: a.kind, size: 44),
                        value: _animals.contains(a.id),
                        title: Text('${animalName(a.kind)} #${a.id}', style: const TextStyle(color: farmInk)),
                        subtitle: Text(
                          _available(a)
                              ? '${FarmBalance.sellAnimal[a.kind.index]} 🪙 · ${farmText('volume', args: {'n': '3'})}'
                              : farmText('animalBusy'),
                          style: const TextStyle(color: farmGreen),
                        ),
                        onChanged: _available(a) && (_animals.contains(a.id) || remaining >= 3)
                            ? (selected) =>
                                  setState(() => selected == true ? _animals.add(a.id) : _animals.remove(a.id))
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FarmButton(
            label: farmText('dispatchValue', args: {'n': '${cargo.revenue}'}),
            icon: Icons.local_shipping_rounded,
            enabled: !_sending && !cargo.isEmpty && cargo.volume <= capacity,
            onTap: _dispatch,
          ),
        ],
      ],
    );
  }
}
