import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/constants/app_colors.dart';
import 'package:grid_wars/core/constants/app_links.dart';
import 'package:grid_wars/feature/settings/domain/entities/version_info_entity.dart';
import 'package:grid_wars/feature/settings/domain/services/app_update_policy.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateSheet extends StatelessWidget {
  const AppUpdateSheet({
    super.key,
    required this.version,
    required this.requirement,
  });

  final VersionInfoEntity version;
  final AppUpdateRequirement requirement;

  bool get isRequired => requirement == AppUpdateRequirement.required;

  String get _storeUrl {
    if (version.storeUrl.trim().isNotEmpty) return version.storeUrl.trim();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => AppLinks.playStoreUrl,
      TargetPlatform.iOS => AppLinks.appStoreSearchUrl,
      _ => AppLinks.developerWebsite,
    };
  }

  Future<void> _openStore(BuildContext context) async {
    final uri = Uri.tryParse(_storeUrl);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text('appUpdate.storeError'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope(
      canPop: !isRequired,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 0, 14, 12 + bottomInset),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.lightBlue.withValues(alpha: 0.7),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      color: AppColors.lightBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.system_update_alt_rounded,
                      color: AppColors.blue,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  (isRequired
                          ? 'appUpdate.requiredTitle'
                          : 'appUpdate.optionalTitle')
                      .tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  version.message.trim().isNotEmpty
                      ? version.message.trim()
                      : (isRequired
                                ? 'appUpdate.requiredMessage'
                                : 'appUpdate.optionalMessage')
                            .tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
                if (version.lastVersion.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${'appUpdate.version'.tr()} ${version.lastVersion}',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: AppColors.blue),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _openStore(context),
                  icon: const Icon(Icons.download_rounded),
                  label: Text('appUpdate.updateNow'.tr()),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (!isRequired) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('appUpdate.later'.tr()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
