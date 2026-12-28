import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/ads/interstitial_ads_service.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'puzzle15_style.dart';

class Puzzle15ResultDialog extends StatefulWidget {
  const Puzzle15ResultDialog({
    super.key,
    required this.moves,
    required this.seconds,
    required this.onReplay,
    required this.onHome,
  });
  final int moves;
  final int seconds;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  State<Puzzle15ResultDialog> createState() => _Puzzle15ResultDialogState();
}

class _Puzzle15ResultDialogState extends State<Puzzle15ResultDialog> {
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
        decoration: puzzleSurface(radius: 28),
        // Content grows with translations/text size; short screens can scroll.
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 360 ? 16 : 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/game_cards/fifteenPuzzle.webp',
                width: 112,
                height: 112,
                cacheWidth: 320,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 10),
              Text(
                LocaleKeys.youWin.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: puzzleCream,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'puzzle15Ui.success'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFACC6B6),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Puzzle15Stat(
                label: 'puzzle15Ui.moves'.tr(),
                value: '${widget.moves}',
              ),
              const SizedBox(height: 12),
              Puzzle15Stat(
                label: LocaleKeys.time.tr(),
                value:
                    '${widget.seconds ~/ 60}:${(widget.seconds % 60).toString().padLeft(2, '0')}',
              ),
              const SizedBox(height: 24),
              Puzzle15Action(
                label: LocaleKeys.playAgain.tr(),
                icon: Icons.replay_rounded,
                onTap: () => _runAction(widget.onReplay),
              ),
              const SizedBox(height: 15),
              Puzzle15Action(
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
