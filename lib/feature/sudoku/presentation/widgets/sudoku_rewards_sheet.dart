import 'package:grid_wars/core/ads/rewarded_interstitial_bonus_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/ads/admob_config.dart';
import 'package:grid_wars/core/ads/rewarded_bonus_button.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_palette.dart';
import '../../domain/entities/sudoku_bonus.dart';
import '../blocs/sudoku_bloc/sudoku_bloc.dart';
import 'sudoku_sheet.dart';

Future<void> showSudokuRewards(BuildContext context) async {
  final bloc = context.read<SudokuBloc>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _Rewards(revision: bloc.roundRevision),
    ),
  );
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.revision});
  final int revision;

  @override
  Widget build(BuildContext context) => SudokuSheet(
    title: 'sudokuUi.gifts'.tr(),
    icon: Icons.card_giftcard_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('ads.optional'.tr(), style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.6)),
        const SizedBox(height: 16),
        if (!AdMobConfig.enabled && AdMobConfig.rewardedInterstitialId == null)
          Text('ads.unavailable'.tr(), style: const TextStyle(color: Colors.white70))
        else
          for (final bonus in SudokuBonus.values)
            if (bonus == SudokuBonus.revealThree ? AdMobConfig.rewardedInterstitialId != null : AdMobConfig.enabled)
              _BonusCard(key: ValueKey(bonus), bonus: bonus, revision: revision),
      ],
    ),
  );
}

class _BonusCard extends StatefulWidget {
  const _BonusCard({super.key, required this.bonus, required this.revision});
  final SudokuBonus bonus;
  final int revision;

  @override
  State<_BonusCard> createState() => _BonusCardState();
}

class _BonusCardState extends State<_BonusCard> {
  final _claimToken = Object();

  bool _claim() {
    final bloc = context.read<SudokuBloc>();
    if (ModalRoute.of(context)?.isCurrent != true || !bloc.canReceiveAdBonus(widget.revision, widget.bonus)) {
      return false;
    }
    // Close the gift route before a last-cell hint can open the win dialog.
    Navigator.of(context).pop();
    bloc.add(RewardedBonus$SudokuEvent(revision: widget.revision, bonus: widget.bonus, claimToken: _claimToken));
    return true;
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<SudokuBloc, SudokuState>(
    builder: (context, state) {
      final bloc = context.read<SudokuBloc>();
      final palette = GamePalette.forGame(HomeScreenApps.sudoku);
      final available = bloc.canReceiveAdBonus(widget.revision, widget.bonus);
      final icon = switch (widget.bonus) {
        SudokuBonus.revealCell => Icons.lightbulb_rounded,
        SudokuBonus.revealThree => Icons.auto_awesome_rounded,
        SudokuBonus.clearWrongNumbers => Icons.auto_fix_high_rounded,
        SudokuBonus.resetMistakes => Icons.favorite_rounded,
      };
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: palette.surface(radius: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFFFFD68B), size: 25),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'sudokuUi.${widget.bonus.name}Title'.tr(),
                    style: TextStyle(color: palette.paper, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'sudokuUi.${widget.bonus.name}Description'.tr(),
              style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.6),
            ),
            const SizedBox(height: 14),
            if (available && widget.bonus == SudokuBonus.revealThree)
              RewardedInterstitialBonusButton(
                label: 'gameBonus.full'.tr(),
                rewardDescription: 'sudokuUi.revealThreeTitle'.tr(),
                isEligible: () => bloc.canReceiveAdBonus(widget.revision, widget.bonus),
                onEarned: _claim,
              )
            else if (available)
              RewardedBonusButton(
                label: 'sudokuUi.watchForBonus'.tr(),
                showExplanation: false,
                inlineFeedback: true,
                isEligible: () => bloc.canReceiveAdBonus(widget.revision, widget.bonus),
                onEarned: _claim,
              )
            else
              Text(
                'sudokuUi.${widget.bonus.name}Unavailable'.tr(),
                style: TextStyle(color: palette.accent, fontSize: 12, height: 1.5),
              ),
          ],
        ),
      );
    },
  );
}
