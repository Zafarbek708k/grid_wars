import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/ads/interstitial_ads_service.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'game2048_style.dart';

class Game2048ResultDialog extends StatefulWidget {
  const Game2048ResultDialog({
    super.key,
    required this.won,
    required this.score,
    required this.best,
    required this.onReplay,
    required this.onHome,
  });
  final bool won;
  final int score;
  final int best;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  State<Game2048ResultDialog> createState() => _Game2048ResultDialogState();
}

class _Game2048ResultDialogState extends State<Game2048ResultDialog> {
  @override
  void initState() {
    super.initState();
    unawaited(InterstitialAdsService.instance.preload());
  }

  void _runAction(VoidCallback action) {
    unawaited(
      InterstitialAdsService.instance.runAtNaturalBreak(
        canShow: () => mounted && ModalRoute.of(context)?.isCurrent == true,
        onContinue: action,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 360 ? 12 : 20,
      vertical: 16,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        decoration: game2048Surface(radius: 28),
        // No fixed height or side-by-side actions: translations, text scaling
        // and short landscape screens can grow/scroll without a Flex overflow.
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 360 ? 16 : 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/game_cards/game2048.webp',
                width: 112,
                height: 112,
                cacheWidth: 320,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 8),
              Text(
                (widget.won ? LocaleKeys.youWin : LocaleKeys.gameOver).tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: game2048Gold,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                (widget.won ? 'game2048Ui.winMessage' : 'game2048Ui.endMessage')
                    .tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFD2B79D),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Game2048Stat(label: LocaleKeys.score.tr(), value: widget.score),
              const SizedBox(height: 12),
              Game2048Stat(
                label: 'game2048Ui.best'.tr(),
                value: widget.best,
                best: true,
              ),
              const SizedBox(height: 24),
              Game2048Action(
                label: LocaleKeys.playAgain.tr(),
                icon: Icons.replay_rounded,
                onTap: () => _runAction(widget.onReplay),
              ),
              const SizedBox(height: 15),
              Game2048Action(
                label: LocaleKeys.backToHome.tr(),
                icon: Icons.home_rounded,
                primary: false,
                onTap: () => _runAction(widget.onHome),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    ),
  );
}
