import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/ads/app_open_ads_service.dart';
import 'package:grid_wars/core/ads/game_ad_preloader.dart';
import 'package:grid_wars/feature/navigation/presentation/blocs/navigator_cubit.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/arcade_navigation_bar.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/home_tab_controller_provider.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/navigator.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin, RouteAware {
  late final TabController _controller;
  late final ValueNotifier<bool> _canPop;
  late final ValueNotifier<int> _currentIndex;
  PageRoute<dynamic>? _pageRoute;
  final _appOpenAds = AppOpenAdsService.instance;
  final _adPreloader = GameAdPreloader();

  final Map<NavBarEnum, GlobalKey<NavigatorState>> _navigatorKeys = {
    NavBarEnum.home: GlobalKey<NavigatorState>(),
    NavBarEnum.games: GlobalKey<NavigatorState>(),
    NavBarEnum.profile: GlobalKey<NavigatorState>(),
  };

  @override
  void initState() {
    super.initState();
    _canPop = ValueNotifier(true);
    _currentIndex = ValueNotifier(0);
    _adPreloader.start();
    _appOpenAds.setHomeTabSelected(true);
    _controller = TabController(
      length: 3,
      vsync: this,
      animationDuration: Duration.zero,
    );
    _controller.addListener(_onTabChange);
  }

  void _onTabChange() {
    final index = _controller.index;
    if (_currentIndex.value != index && _pageRoute?.isCurrent == true) {
      _setHomeOrientation(index == 0);
    }
    _currentIndex.value = index;
    _adPreloader.selectHome(index == 0);
    _appOpenAds.setHomeTabSelected(index == 0);
    _canPop.value = index == 0;
  }

  void _setHomeOrientation(bool home) {
    unawaited(
      SystemChrome.setPreferredOrientations(
        home ? const [DeviceOrientation.portraitUp] : DeviceOrientation.values,
      ),
    );
  }

  // Some games reset orientation in dispose, after didPopNext has fired.
  void _onTransition(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _pageRoute?.isCurrent == true &&
          _currentIndex.value == 0) {
        _setHomeOrientation(true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && !identical(route, _pageRoute)) {
      _pageRoute?.secondaryAnimation?.removeStatusListener(_onTransition);
      if (_pageRoute != null) _appOpenAds.routeObserver.unsubscribe(this);
      _pageRoute = route;
      route.secondaryAnimation?.addStatusListener(_onTransition);
      _appOpenAds.routeObserver.subscribe(this, route);
      _appOpenAds.setMainRouteVisible(true);
    }
  }

  @override
  void didPush() {
    if (_currentIndex.value == 0) _setHomeOrientation(true);
    _appOpenAds.setMainRouteVisible(true);
  }

  @override
  void didPushNext() {
    if (_currentIndex.value == 0) _setHomeOrientation(false);
    _appOpenAds.setMainRouteVisible(false);
    _adPreloader.setGameVisible(true);
  }

  @override
  void didPopNext() {
    if (_currentIndex.value == 0) _setHomeOrientation(true);
    _adPreloader.setGameVisible(false);
    _appOpenAds.setMainRouteVisible(true);
  }

  @override
  void didPop() => _appOpenAds.setMainRouteVisible(false);

  @override
  void dispose() {
    _pageRoute?.secondaryAnimation?.removeStatusListener(_onTransition);
    _adPreloader.dispose();
    if (_pageRoute != null) _appOpenAds.routeObserver.unsubscribe(this);
    _appOpenAds.setMainRouteVisible(false);
    _appOpenAds.setHomeTabSelected(false);
    _controller.removeListener(_onTabChange);
    _controller.dispose();
    _canPop.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BottomNavigationBarCubit, BottomNavigationBarState>(
      listenWhen: (o, n) => o.index != n.index && n.index != -1,
      listener: (context, state) {
        _controller.animateTo(state.index);
        context.read<BottomNavigationBarCubit>().changeIndex(-1);
      },
      child: HomeTabControllerProvider(
        controller: _controller,
        child: ValueListenableBuilder(
          valueListenable: _canPop,
          builder: (context, canPop, child) {
            return PopScope(
              canPop: canPop,
              onPopInvokedWithResult: (bool didPop, result) async {
                if (didPop) return;
                final navigator =
                    _navigatorKeys[NavBarEnum.values[_currentIndex.value]]!
                        .currentState;
                final isFirstRoute = !(await navigator?.maybePop() ?? false);
                if (isFirstRoute && context.mounted) {
                  context.read<BottomNavigationBarCubit>().changeIndex(0);
                }
              },
              child: child ?? const SizedBox.shrink(),
            );
          },
          child: Scaffold(
            extendBody: true,
            resizeToAvoidBottomInset: true,
            body: TabBarView(
              controller: _controller,
              physics: const NeverScrollableScrollPhysics(),
              children: NavBarEnum.values
                  .map(
                    (tab) => TabNavigator(
                      navigatorKey: _navigatorKeys[tab]!,
                      tabItem: tab,
                    ),
                  )
                  .toList(),
            ),
            bottomNavigationBar: ValueListenableBuilder(
              valueListenable: _currentIndex,
              builder: (context, index, _) => ArcadeNavigationBar(
                currentIndex: index,
                onSelected: (index) =>
                    context.read<BottomNavigationBarCubit>().changeIndex(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
