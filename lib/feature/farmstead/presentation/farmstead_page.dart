import 'dart:async';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/farm_engine.dart';
import '../game/farm_game.dart';
import 'farm_cubit.dart';
import 'farm_hud.dart';
import 'farm_menu.dart';
import 'farm_overlays.dart';
import 'farm_sheets.dart';
import 'farm_widgets.dart';
import 'farm_strings.dart';
import 'farm_responsive.dart';

class FarmsteadPage extends StatelessWidget {
  const FarmsteadPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => FarmCubit(), child: const _FarmView());
}

class _FarmView extends StatefulWidget {
  const _FarmView();
  @override
  State<_FarmView> createState() => _FarmViewState();
}

class _FarmViewState extends State<_FarmView> with WidgetsBindingObserver {
  late final FarmCubit _cubit;
  late final FarmGame _game;
  late final Widget _canvas;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
    _cubit = context.read<FarmCubit>();
    _game = FarmGame(_cubit);
    _canvas = RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) {
          switch (_game.tap(details.localPosition)) {
            case FarmBuilding.well:
              _cubit.action((e) => e.refill());
            case FarmBuilding.warehouse:
            case FarmBuilding.truck:
              unawaited(showFarmSheet(context, 'warehouse'));
            case FarmBuilding.upgradeWell:
              unawaited(showFarmSheet(context, 'upgrades', building: 0));
            case FarmBuilding.upgradeWarehouse:
              unawaited(showFarmSheet(context, 'upgrades', building: 1));
            case FarmBuilding.upgradeTruck:
              unawaited(showFarmSheet(context, 'upgrades', building: 2));
            case null:
              break;
          }
        },
        child: GameWidget(game: _game),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _cubit.backgrounded = state != AppLifecycleState.resumed;
    if (_cubit.backgrounded) _cubit.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(SystemChrome.setPreferredOrientations(DeviceOrientation.values));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<FarmCubit, int>(
    builder: (context, _) => PopScope(
      canPop: _cubit.inMenu,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_cubit.engine?.playing == true) {
          _cubit.pause();
        } else {
          _cubit.menu();
        }
      },
      child: Scaffold(
        backgroundColor: farmCream,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    FarmScrollRegion(maxHeight: constraints.maxHeight * .34, child: const FarmHud()),
                    Expanded(
                      child: Semantics(label: farmText('howTo'), child: _canvas),
                    ),
                    FarmScrollRegion(maxHeight: constraints.maxHeight * .26, child: const FarmToolbar()),
                  ],
                ),
              ),
              const FarmOverlays(),
              if (_cubit.inMenu) const Positioned.fill(child: FarmMenu()),
            ],
          ),
        ),
      ),
    ),
  );
}
