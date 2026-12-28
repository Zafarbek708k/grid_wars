import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/ads/rewarded_bonus_button.dart';
import '../../../core/ads/admob_config.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_types.dart';
import 'farm_cubit.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmOverlays extends StatelessWidget {
  const FarmOverlays({super.key});
  Future<void> _restart(BuildContext context) async {
    final c = context.read<FarmCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(farmText('restart')),
        content: Text(farmText('restartWarning')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(farmText('cancel'))),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(farmText('restart'))),
        ],
      ),
    );
    if (ok == true && !c.isClosed) c.start(c.engine!.level.id);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<FarmCubit, int>(
    builder: (context, _) {
      final c = context.read<FarmCubit>(), e = c.engine;
      if (c.inMenu || e == null || e.playing) return const SizedBox.shrink();
      final paused = e.status == FarmStatus.paused, won = e.status == FarmStatus.completed;
      if (won && c.saleCelebrationLeft > 0) {
        return const Positioned.fill(child: AbsorbPointer(child: SizedBox.expand()));
      }
      final title = c.tutorial
          ? farmText('help')
          : paused
          ? farmText('paused')
          : farmText(won ? 'completed' : 'failed');
      return Positioned.fill(
        child: ColoredBox(
          color: const Color(0x990d281f),
          child: FarmPanel(
            title: title,
            children: [
              if (c.tutorial) ...[
                const Icon(Icons.touch_app_rounded, color: farmGreen, size: 44),
                const SizedBox(height: 14),
                Text(
                  farmText('tutorial.${e.level.id}'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: farmInk, fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 12),
                Text(
                  farmText('howTo'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: farmInk, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 18),
                FarmButton(label: farmText('gotIt'), onTap: c.dismissTutorial),
              ] else if (paused) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: farmText('sound'),
                      onPressed: c.toggleSound,
                      icon: Icon(c.sound ? Icons.volume_up : Icons.volume_off, color: farmGreen),
                    ),
                    IconButton(
                      tooltip: farmText('vibration'),
                      onPressed: c.toggleVibration,
                      icon: Icon(c.vibration ? Icons.vibration : Icons.phonelink_erase, color: farmGreen),
                    ),
                  ],
                ),
                FarmButton(label: farmText('resume'), icon: Icons.play_arrow, onTap: c.resume),
                if (AdMobConfig.enabled && c.canReceiveAdBonus(e.runId)) ...[
                  const SizedBox(height: 16),
                  RewardedBonusButton(
                    key: ValueKey('ad-${e.runId}'),
                    label: 'ads.farmBonus'.tr(namedArgs: {'n': '${FarmBalance.rewardedCoins}'}),
                    isEligible: () => c.canReceiveAdBonus(e.runId),
                    onEarned: () => c.grantAdBonus(e.runId),
                    color: const Color(0xFF8D713D),
                    textColor: farmInk,
                  ),
                ],
                const SizedBox(height: 12),
                FarmButton(label: farmText('restart'), icon: Icons.refresh, color: const Color(0xffb6874f), onTap: () => _restart(context)),
                const SizedBox(height: 12),
                FarmButton(label: farmText('menu'), icon: Icons.grid_view, color: const Color(0xff81958a), onTap: c.menu),
              ] else ...[
                if (won) Text('★' * e.medal, style: const TextStyle(color: Color(0xffd8a23d), fontSize: 45)),
                Text(
                  farmText('timeResult', args: {'time': farmTime(e.elapsed)}),
                  style: const TextStyle(color: farmInk, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ...e.level.goals.map((g) => GoalRow(goal: g, value: e.progress(g))),
                if (!won)
                  Text(
                    farmText('failureTip'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: farmInk),
                  ),
                const SizedBox(height: 16),
                if (won && e.level.id < 12) ...[
                  FarmButton(label: farmText('next'), icon: Icons.arrow_forward, onTap: () => c.start(e.level.id + 1)),
                  const SizedBox(height: 12),
                ],
                FarmButton(label: farmText('replay'), icon: Icons.refresh, onTap: () => c.start(e.level.id)),
                const SizedBox(height: 12),
                FarmButton(label: farmText('menu'), color: const Color(0xff81958a), onTap: c.menu),
              ],
            ],
          ),
        ),
      );
    },
  );
}
