import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/ads/admob_config.dart';
import 'package:grid_wars/core/ads/rewarded_ads_service.dart';
import 'package:grid_wars/core/ads/rewarded_bonus_button.dart';

import '../../domain/services/platformer_wallet.dart';
import '../controllers/game_controller.dart';

class AmmoPanel extends StatefulWidget {
  const AmmoPanel({super.key, required this.controller});
  final GameController controller;

  @override
  State<AmmoPanel> createState() => _AmmoPanelState();
}

class _AmmoPanelState extends State<AmmoPanel> {
  late final level = widget.controller.level;
  PlatformerWallet get wallet => widget.controller.wallet;
  bool get valid =>
      mounted &&
      identical(level, widget.controller.level) &&
      widget.controller.status == GameStatus.paused &&
      ModalRoute.of(context)?.isCurrent == true;

  bool _add(bool rewarded) {
    if (!valid) return false;
    final success = rewarded ? wallet.rewardAmmo() : wallet.buyAmmo();
    if (success) setState(() {});
    return success;
  }

  @override
  Widget build(BuildContext context) {
    const coins = PlatformerWallet.packCost;
    const shots = PlatformerWallet.packSize;
    const bonus = PlatformerWallet.adShots;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'runner.stock'.tr(
            args: [wallet.ammo.toString(), PlatformerWallet.capacity.toString(), wallet.balance.toString()],
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 12),
        if (wallet.ammo + shots <= PlatformerWallet.capacity)
          ValueListenableBuilder<bool>(
            valueListenable: RewardedAdsService.instance.busy,
            builder: (_, busy, _) => SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffffcc5b),
                  foregroundColor: const Color(0xff392913),
                  disabledForegroundColor: Colors.white60,
                  disabledBackgroundColor: Colors.white10,
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.monetization_on_rounded),
                label: Text('runner.pack'.tr(args: [shots.toString(), coins.toString()]), textAlign: TextAlign.center),
                onPressed: !busy && wallet.canBuyAmmo ? () => _add(false) : null,
              ),
            ),
          )
        else
          Text(
            'runner.full'.tr(),
            style: const TextStyle(color: Color(0xff91efce)),
            textAlign: TextAlign.center,
          ),
        if (AdMobConfig.enabled && wallet.canEarnAmmo) ...[
          const SizedBox(height: 14),
          RewardedBonusButton(
            color: const Color(0xff258397),
            inlineFeedback: true,
            label: 'runner.video'.tr(args: [bonus.toString()]),
            isEligible: () => valid && wallet.canEarnAmmo,
            onEarned: () => _add(true),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'runner.stomp'.tr(),
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

Future<void> openAmmoPanel(BuildContext context, GameController controller) async {
  if (controller.status != GameStatus.playing) return;
  controller.pauseGame();
  try {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff12283b),
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(maxWidth: 460, maxHeight: MediaQuery.sizeOf(context).height * .94),
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AmmoPanel(controller: controller),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(sheet), child: Text('runner.back'.tr())),
            ],
          ),
        ),
      ),
    );
  } finally {
    if (context.mounted &&
        ModalRoute.of(context)?.isCurrent == true &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      controller.resumeGame();
    }
  }
}
