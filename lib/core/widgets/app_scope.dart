import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../ads/app_open_ads_service.dart';
import '../ads/admob_config.dart';
import '../ads/rewarded_ads_service.dart';

class GridWarsAppScope extends StatefulWidget {
  const GridWarsAppScope({super.key, required this.child});

  final Widget child;

  @override
  State<GridWarsAppScope> createState() => GridWarsAppScopeState();
}

class GridWarsAppScopeState extends State<GridWarsAppScope> {
  @override
  void initState() {
    super.initState();
    AppOpenAdsService.instance.start();
    // Refresh UMP silently after rendering. No ad SDK initialization or forms
    // here, and neither network nor consent is awaited before gameplay starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && AdMobConfig.enabled) {
        unawaited(RewardedAdsService.instance.privacy.refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ru'), Locale('uz')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: true,
      child: widget.child,
    );
  }
}
