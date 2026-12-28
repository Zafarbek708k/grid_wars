import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/ads/rewarded_bonus_button.dart';
import '../../../core/ads/rewarded_interstitial_bonus_button.dart';
import '../../../core/ads/admob_config.dart';
import '../domain/farm_balance.dart';
import 'farm_cubit.dart';
import 'farm_widgets.dart';

class FarmGifts extends StatelessWidget {
  const FarmGifts({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FarmCubit>(), e = c.engine!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (c.canReceiveAdBonus(e.runId)) ...[
          if (AdMobConfig.enabled) ...[
            const SizedBox(height: 16),
            RewardedBonusButton(
              key: ValueKey('ad-${e.runId}'),
              label: 'ads.farmBonus'.tr(namedArgs: {'n': '${FarmBalance.rewardedCoins}'}),
              isEligible: () => c.canReceiveAdBonus(e.runId),
              onEarned: () => c.grantAdBonus(e.runId),
              color: const Color(0xFF8D713D),
              textColor: farmInk,
              inlineFeedback: true,
            ),
          ],
          if (AdMobConfig.rewardedInterstitialId != null) ...[
            const SizedBox(height: 10),
            RewardedInterstitialBonusButton(
              key: ValueKey('rewarded-interstitial-${e.runId}'),
              label: 'ads.rewardedInterstitialButton'.tr(namedArgs: {'n': '${FarmBalance.largeRewardedCoins}'}),
              rewardDescription: 'ads.rewardedInterstitialFarmReward'.tr(
                namedArgs: {'n': '${FarmBalance.largeRewardedCoins}'},
              ),
              isEligible: () => c.canReceiveAdBonus(e.runId),
              onEarned: () => c.grantAdBonus(e.runId, large: true),
              color: const Color(0xFF5C6FC7),
              textColor: farmInk,
            ),
          ],
        ] else
          Text(
            'ads.earned'.tr(),
            style: const TextStyle(color: farmGreen, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
