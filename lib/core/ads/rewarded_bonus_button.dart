import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../widgets/buttons/clay_button.dart';
import 'admob_config.dart';
import 'rewarded_ads_service.dart';
import 'ad_diagnostics.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

/// One deliberate tap starts one bonus flow. Leaving this widget while an ad
/// loads cancels presentation; callbacks always target the original game run.
class RewardedBonusButton extends StatefulWidget {
  const RewardedBonusButton({
    super.key,
    required this.label,
    required this.isEligible,
    required this.onEarned,
    this.color = const Color(0xFF8A63C9),
    this.textColor = Colors.white70,
    this.showExplanation = true,
    this.inlineFeedback = false,
  });

  final String label;
  final bool Function() isEligible;
  final bool Function() onEarned;
  final Color color;
  final Color textColor;
  final bool showExplanation;
  final bool inlineFeedback;

  @override
  State<RewardedBonusButton> createState() => _RewardedBonusButtonState();
}

class _RewardedBonusButtonState extends State<RewardedBonusButton> {
  bool _waiting = false;
  String? _feedback;

  Future<void> _watch() async {
    if (_waiting || RewardedAdsService.instance.busy.value) return;
    final eligible = widget.isEligible;
    final grant = widget.onEarned;
    bool canShow() => mounted && ModalRoute.of(context)?.isCurrent == true && eligible();
    if (!canShow()) return;
    setState(() {
      _waiting = true;
      _feedback = null;
    });
    final result = await RewardedAdsService.instance.show(canShow: canShow, onEarned: grant);
    if (!mounted) return;
    setState(() => _waiting = false);
    if (result == RewardedResult.cancelled) return;
    final key = switch (result) {
      RewardedResult.earned => 'ads.earned',
      RewardedResult.skipped => 'ads.skipped',
      RewardedResult.busy => 'ads.busy',
      _ => 'ads.unavailable',
    };
    if (ModalRoute.of(context)?.isCurrent == true) {
      final failure = RewardedAdsService.instance.diagnostics.lastFailure;
      final displayKey = result == RewardedResult.unavailable && failure?.stage == AdStage.plugin
          ? 'ads.pluginUnavailable'
          : result == RewardedResult.unavailable && failure?.stage == AdStage.consent
          ? 'ads.consentUnavailable'
          : key;
      final rawDetails = !kReleaseMode && result == RewardedResult.unavailable && failure != null ? failure.description : '';
      final details = rawDetails.isEmpty ? '' : '\n${rawDetails.length > 300 ? '${rawDetails.substring(0, 300)}…' : rawDetails}';
      if (widget.inlineFeedback) {
        setState(() => _feedback = '${displayKey.tr()}$details');
        return;
      }
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text('${displayKey.tr()}$details', maxLines: 8, overflow: TextOverflow.ellipsis),
          duration: Duration(seconds: details.isEmpty ? 4 : 12),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AdMobConfig.enabled) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: RewardedAdsService.instance.busy,
      builder: (context, busy, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            enabled: !busy,
            child: IgnorePointer(
              ignoring: busy,
              child: Opacity(
                opacity: busy ? .6 : 1,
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
          ),
          if (widget.showExplanation) ...[
            const SizedBox(height: 8),
            Text(
              'ads.optional'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, height: 1.4, color: widget.textColor),
            ),
          ],
          if (_feedback != null) ...[
            const SizedBox(height: 10),
            Text(_feedback!, style: TextStyle(fontSize: 12, height: 1.5, color: widget.textColor)),
          ],
        ],
      ),
    );
  }
}
