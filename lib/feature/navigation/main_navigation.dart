import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/feature/navigation/presentation/blocs/navigator_cubit.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/arcade_navigation_bar.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/home_tab_controller_provider.dart';
import 'package:grid_wars/feature/navigation/presentation/presentation/navigator.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> with SingleTickerProviderStateMixin {
  late final TabController _controller;
  late final ValueNotifier<bool> _canPop;
  late final ValueNotifier<int> _currentIndex;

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
    _controller = TabController(length: 3, vsync: this, animationDuration: Duration.zero);
    _controller.addListener(_onTabChange);
  }

  void _onTabChange() {
    final index = _controller.index;
    _currentIndex.value = index;
    _canPop.value = index == 0;
  }

  @override
  void dispose() {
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
                final navigator = _navigatorKeys[NavBarEnum.values[_currentIndex.value]]!.currentState;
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
                  .map((tab) => TabNavigator(navigatorKey: _navigatorKeys[tab]!, tabItem: tab))
                  .toList(),
            ),
            bottomNavigationBar: ValueListenableBuilder(
              valueListenable: _currentIndex,
              builder: (context, index, _) => ArcadeNavigationBar(
                currentIndex: index,
                onSelected: (index) => context.read<BottomNavigationBarCubit>().changeIndex(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
