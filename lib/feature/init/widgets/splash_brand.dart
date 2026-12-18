import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';

class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            label: LocaleKeys.appName.tr(),
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  Transform.translate(
                    offset: const Offset(0, 3),
                    child: Text(LocaleKeys.appName.tr(), style: _wordmark.copyWith(color: const Color(0xFF22405E))),
                  ),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFFFFF), Color(0xFFC7FAFF), Color(0xFF77D8EA)],
                    ).createShader(bounds),
                    child: Text(LocaleKeys.appName.tr(), style: _wordmark),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            LocaleKeys.splashTagline.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFE0EAF6), fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            LocaleKeys.splashCollection.tr(
              namedArgs: {'n': '${HomeScreenApps.values.where((game) => game.isActive).length}'},
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8FAAC3),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      builder: (context, child) {
        final reveal = const Interval(0.20, 0.58, curve: Curves.easeOutCubic).transform(progress.value);
        return Opacity(
          opacity: reveal,
          child: Transform.translate(offset: Offset(0, (1 - reveal) * 20), child: child),
        );
      },
    );
  }

  static const _wordmark = TextStyle(
    fontSize: 49,
    height: 1.15,
    fontWeight: FontWeight.w900,
    letterSpacing: -2.2,
    color: Colors.white,
    shadows: [Shadow(color: Color(0x66060B17), blurRadius: 18, offset: Offset(0, 7))],
  );
}

class SplashFooter extends StatelessWidget {
  const SplashFooter({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF111F33),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFF314961)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Color(0xFF8CE6CC), size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                LocaleKeys.splashOffline.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFBFD6E5), fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      builder: (context, child) {
        final reveal = const Interval(0.36, 0.72, curve: Curves.easeOut).transform(progress.value);
        return Opacity(opacity: reveal, child: child);
      },
    );
  }
}
