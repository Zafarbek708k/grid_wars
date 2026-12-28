import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../widgets/buttons/clay_button.dart';
import 'rewarded_ads_service.dart';

/// UMP exposes this entry point when the user's region/choices require it.
class AdPrivacyOptions extends StatefulWidget {
  const AdPrivacyOptions({super.key});
  @override
  State<AdPrivacyOptions> createState() => _AdPrivacyOptionsState();
}

class _AdPrivacyOptionsState extends State<AdPrivacyOptions> {
  Future<void> _open() async {
    final ok = await RewardedAdsService.instance.showPrivacyOptions(() => mounted && ModalRoute.of(context)?.isCurrent == true);
    if (!mounted || ok) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ads.privacyUnavailable'.tr())));
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: RewardedAdsService.instance.privacy.requiredOptions,
    builder: (context, required, _) {
      if (!required) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: ValueListenableBuilder<bool>(
          valueListenable: RewardedAdsService.instance.busy,
          builder: (context, busy, _) => IgnorePointer(
            ignoring: busy,
            child: Opacity(
              opacity: busy ? .6 : 1,
              child: ClayButton(
                label: 'ads.privacy'.tr(),
                onTap: _open,
                expand: true,
                wrapLabel: true,
                icon: Icons.privacy_tip_outlined,
                color: const Color(0xFF78659C),
              ),
            ),
          ),
        ),
      );
    },
  );
}
