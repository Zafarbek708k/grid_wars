import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/feature/init/widgets/splash_atmosphere.dart';
import 'package:grid_wars/feature/init/widgets/splash_brand.dart';
import 'package:grid_wars/feature/init/widgets/splash_hero.dart';
import 'package:grid_wars/feature/navigation/main_navigation.dart';
import 'package:grid_wars/feature/settings/presentation/blocs/app_config_bloc/app_config_bloc.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  Timer? _navigationTimer;
  bool _started = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    // Resolving the lazy provider starts its existing initialization once.
    context.read<AppConfigBloc>();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
    _navigationTimer = Timer(const Duration(milliseconds: 2600), _openLibrary);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1;
    } else if (!_started) {
      _intro.forward();
    }
    _started = true;
  }

  void _openLibrary() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: _reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => const MainNavigation(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: const Color(0xFF080F1F),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF080F1F),
        body: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(child: CustomPaint(painter: SplashAtmosphere(_intro))),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  children: [
                    Text(
                      LocaleKeys.splashEyebrow.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF80B6C8),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.3,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 352,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SplashHero(progress: _intro),
                                const SizedBox(height: 12),
                                SplashBrand(progress: _intro),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SplashFooter(progress: _intro),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
