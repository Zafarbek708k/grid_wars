import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/constants/locale_keys.dart';
import '../../../../core/widgets/buttons/clay_button.dart';
import 'profile_card.dart';

class PrivacyPolicyCard extends StatelessWidget {
  const PrivacyPolicyCard({super.key});

  Future<void> _open(BuildContext context, String address) async {
    try {
      if (await launchUrl(Uri.parse(address), mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // A missing browser or platform failure must not break the Profile tab.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('privacyLinks.failed'.tr())));
  }

  @override
  Widget build(BuildContext context) => ProfileCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('privacyLinks.description'.tr(), style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 13)),
        const SizedBox(height: 14),
        ClayButton(
          onTap: () => _open(context, AppLinks.privacyPolicy),
          label: LocaleKeys.privacyPolicy.tr(),
          icon: Icons.policy_outlined,
          color: const Color(0xFF70649E),
          expand: true,
          wrapLabel: true,
        ),
        const SizedBox(height: 12),
        ClayButton(
          onTap: () => _open(context, AppLinks.support),
          label: 'privacyLinks.support'.tr(),
          icon: Icons.support_agent_rounded,
          color: const Color(0xFF477B91),
          expand: true,
          wrapLabel: true,
        ),
      ],
    ),
  );
}
