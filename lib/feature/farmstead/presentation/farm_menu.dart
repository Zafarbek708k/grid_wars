import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/farm_levels.dart';
import 'farm_cubit.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';
import 'farm_postcard.dart';

class FarmMenu extends StatelessWidget {
  const FarmMenu({super.key});
  Future<void> _brief(BuildContext context, int id) async {
    final cubit = context.read<FarmCubit>(), level = FarmLevel.byId(id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => SafeArea(
        child: FarmPanel(
          title: farmText('level', args: {'n': '$id'}),
          children: [
            ...level.goals.map((g) => GoalRow(goal: g, value: 0)),
            const SizedBox(height: 10),
            Text(
              farmText('startCoins', args: {'n': '${level.coins}'}),
              style: const TextStyle(color: farmInk),
            ),
            const SizedBox(height: 8),
            Text(
              farmText(
                'medalTimes',
                args: {'gold': farmTime(level.gold.toDouble()), 'silver': farmTime(level.silver.toDouble())},
              ),
              style: const TextStyle(color: farmInk),
            ),
            if (cubit.canContinue)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  farmText('replaceRun'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.deepOrange),
                ),
              ),
            const SizedBox(height: 18),
            FarmButton(
              label: farmText('start'),
              icon: Icons.play_arrow_rounded,
              onTap: () {
                Navigator.pop(sheet);
                cubit.start(id);
              },
            ),
            const SizedBox(height: 10),
            FarmButton(label: farmText('cancel'), color: const Color(0xff899a88), onTap: () => Navigator.pop(sheet)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xffe9efdc),
    child: SafeArea(
      child: BlocBuilder<FarmCubit, int>(
        builder: (context, _) {
          final c = context.read<FarmCubit>();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: farmText('exit'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: farmInk),
                  ),
                  const Spacer(),
                  _setting(Icons.volume_up, Icons.volume_off, c.sound, c.toggleSound, farmText('sound')),
                  _setting(
                    Icons.vibration,
                    Icons.phonelink_erase,
                    c.vibration,
                    c.toggleVibration,
                    farmText('vibration'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const FarmPostcard(),
              const SizedBox(height: 16),
              Text(
                farmText('title'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: farmInk, fontSize: 34, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                farmText('tagline'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: farmGreen, fontSize: 14),
              ),
              const SizedBox(height: 20),
              if (c.loading) const LinearProgressIndicator(color: farmGreen),
              if (c.repository.futureVersion) Text(farmText('futureSave'), style: const TextStyle(color: Colors.red)),
              if (c.canContinue && !c.readOnly) ...[
                FarmButton(label: farmText('continue'), icon: Icons.play_arrow_rounded, onTap: c.continueRun),
                const SizedBox(height: 16),
              ],
              Text(
                farmText('chooseLevel'),
                style: const TextStyle(color: farmInk, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final scaler = MediaQuery.textScalerOf(context);
                  final columns = (constraints.maxWidth / math.max(96, scaler.scale(26) * 3.8)).floor().clamp(1, 3);
                  final tileHeight = math.max(
                    96.0,
                    (scaler.scale(26) + scaler.scale(15) + scaler.scale(11)) * 1.4 + 24,
                  );
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: tileHeight,
                    ),
                    itemBuilder: (context, i) {
                      final id = i + 1, open = id <= c.unlocked && !c.readOnly, result = c.results['$id'] as Map?;
                      return Semantics(
                        button: true,
                        label: farmText('level', args: {'n': '$id'}),
                        enabled: open,
                        child: Material(
                          color: open ? Colors.white.withValues(alpha: 0.9) : const Color(0xffd8dfce),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: open ? () => _brief(context, id) : null,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                open
                                    ? Text(
                                        '$id',
                                        style: const TextStyle(
                                          color: farmInk,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      )
                                    : const Icon(Icons.lock_outline, color: Colors.black38),
                                if (result != null) ...[
                                  Text(
                                    '★' * (result['medal'] as int),
                                    style: const TextStyle(color: Color(0xffd49526), fontSize: 15),
                                  ),
                                  Text(
                                    farmTime((result['best'] as num).toDouble()),
                                    style: const TextStyle(color: farmGreen, fontSize: 11),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                farmText('howTo'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: farmInk, fontSize: 13, height: 1.6),
              ),
              if (c.saveError)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: FarmButton(label: farmText('saveError'), onTap: () => c.save()),
                ),
            ],
          );
        },
      ),
    ),
  );
  Widget _setting(IconData on, IconData off, bool selected, VoidCallback tap, String label) => IconButton(
    tooltip: label,
    onPressed: tap,
    icon: Icon(selected ? on : off, color: farmGreen),
  );
}
