import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../widgets/buttons/clay_button.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';

/// Rewarded interstitials require a pre-ad screen with clear reward details
/// and an explicit way to skip. This widget keeps that choice beside the bonus.
class RewardedInterstitialBonusButton extends StatefulWidget {
  const RewardedInterstitialBonusButton({
    super.key,
    required this.label,
    required this.rewardDescription,
    required this.isEligible,
    required this.onEarned,
    this.color = const Color(0xFF8A63C9),
    this.textColor = Colors.white70,
  });

  final String label;
  final String rewardDescription;
  final bool Function() isEligible;
  final bool Function() onEarned;
  final Color color;
  final Color textColor;

  @override
  State<RewardedInterstitialBonusButton> createState() => _RewardedInterstitialBonusButtonState();
}

class _RewardedInterstitialBonusButtonState extends State<RewardedInterstitialBonusButton> {
  bool _waiting = false;
  String? _feedback;

  Future<void> _watch() async {
    final service = RewardedAdsService.instance;
    if (_waiting || service.busy.value || !widget.isEligible()) return;
    bool canShow() => mounted && ModalRoute.of(context)?.isCurrent == true && widget.isEligible();
    setState(() {
      _waiting = true;
      _feedback = null;
    });
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF172537),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF75C9F5), width: 1.2),
        ),
        icon: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF83D5FF), size: 34),
        title: Text(
          'ads.rewardedInterstitialTitle'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'ads.rewardedInterstitialBody'.tr(namedArgs: {'reward': widget.rewardDescription}),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text('ads.skipAd'.tr())),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text('ads.continueToAd'.tr())),
        ],
      ),
    );
    if (!mounted) return;
    if (accepted != true || !canShow()) {
      setState(() => _waiting = false);
      return;
    }

    final result = await service.showRewardedInterstitial(canShow: canShow, onEarned: widget.onEarned);
    if (!mounted) return;
    setState(() => _waiting = false);
    if (result == RewardedResult.cancelled) return;
    final message = switch (result) {
      RewardedResult.earned => 'ads.earned',
      RewardedResult.skipped => 'ads.skipped',
      RewardedResult.busy => 'ads.busy',
      _ => 'ads.unavailable',
    };
    if (ModalRoute.of(context)?.isCurrent == true) setState(() => _feedback = message.tr());
  }

  @override
  Widget build(BuildContext context) {
    if (AdMobConfig.rewardedInterstitialId == null) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<bool>(
      valueListenable: RewardedAdsService.instance.busy,
      builder: (context, busy, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: busy ? .6 : 1,
            child: IgnorePointer(
              ignoring: busy || _waiting,
              child: ClayButton(
                onTap: _watch,
                label: _waiting ? 'ads.loading'.tr() : widget.label,
                icon: _waiting ? Icons.hourglass_top_rounded : Icons.ondemand_video_rounded,
                color: widget.color,
                expand: true,
                wrapLabel: true,
              ),
            ),
          ),
          if (_feedback != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _feedback!,
                textAlign: TextAlign.center,
                style: TextStyle(color: widget.textColor),
              ),
            ),
        ],
      ),
    );
  }
}
