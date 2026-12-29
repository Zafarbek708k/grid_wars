import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';

import '../../domain/services/platformer_wallet.dart';
import '../widgets/hero_picker.dart';
import '../widgets/platformer_intro_scene.dart';
import 'platformer_game_page.dart';

class PlatformerHomeScreen extends StatefulWidget {
  const PlatformerHomeScreen({super.key});

  @override
  State<PlatformerHomeScreen> createState() => _PlatformerHomeScreenState();
}

class _PlatformerHomeScreenState extends State<PlatformerHomeScreen> {
  final wallet = PlatformerWallet();
  late RunnerHero preview = wallet.selected;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    // The lobby stays mounted throughout play. Keep both pages in the
    // same landscape orientation, whichever side the player prefers.
    unawaited(
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]),
    );
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setPreferredOrientations(DeviceOrientation.values));
    super.dispose();
  }

  Future<void> _action() async {
    if (_playing) return;
    if (preview != wallet.selected) {
      if (wallet.equip(preview)) {
        HapticFeedback.selectionClick();
        setState(() {});
      }
      return;
    }
    _playing = true;
    try {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlatformerGamePage(wallet: wallet)));
    } finally {
      _playing = false;
      if (mounted) {
        setState(() => preview = wallet.selected);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF091F2C),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF144956), Color(0xFF0C2938), Color(0xFF081823)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 16, 0),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 48,
                      child: ClayBackButton(onTap: () => Navigator.pop(context), color: const Color(0xFF287681)),
                    ),
                    const Spacer(),
                    Flexible(
                      flex: 4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            _stat(Icons.bolt_rounded, '${wallet.ammo}', const Color(0xff7beffe)),
                            const SizedBox(width: 8),
                            _stat(Icons.monetization_on_rounded, '${wallet.balance}', const Color(0xffffd36b)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) {
                    if (box.maxWidth > box.maxHeight * 1.25) {
                      return Row(
                        children: [
                          Expanded(child: PlatformerIntroScene(hero: preview)),
                          Expanded(child: Center(child: _details(box.maxWidth / 2))),
                        ],
                      );
                    }
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Column(
                          children: [
                            Expanded(child: PlatformerIntroScene(hero: preview)),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: box.maxHeight * .70),
                              child: _details(box.maxWidth),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xff0a2634),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: .4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ],
    ),
  );

  Widget _details(double width) {
    final owned = wallet.owns(preview);
    final current = preview == wallet.selected;
    final short = preview.price - wallet.balance;
    final enabled = owned || short <= 0;
    final label = current
        ? 'platformerIntro.start'.tr()
        : owned
        ? 'runner.equip'.tr()
        : enabled
        ? 'runner.buy'.tr(args: ['${preview.price}'])
        : 'runner.short'.tr(args: [short.toString()]);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: (width - 32).clamp(288.0, 420.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'SUPER PLATFORMER',
                style: TextStyle(
                  color: Color(0xFFFFD773),
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  shadows: [
                    Shadow(color: Color(0xFF8E501C), offset: Offset(0, 3)),
                    Shadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 8)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            HeroPicker(wallet: wallet, preview: preview, onSelect: (hero) => setState(() => preview = hero)),
            const SizedBox(height: 12),
            Text(
              'runner.${preview.name}Perk'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: heroAccent(preview), fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Opacity(
              opacity: enabled ? 1 : .68,
              child: IgnorePointer(
                ignoring: !enabled,
                child: ArcadePressable(
                  radius: 18,
                  onTap: _action,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFE49A), Color(0xFFFFC44A), Color(0xFFEDA12C)],
                      ),
                      border: Border.all(color: const Color(0xFFFFEBB3)),
                      boxShadow: const [
                        BoxShadow(color: Color(0xFF9A5B20), offset: Offset(0, 5)),
                        BoxShadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 10)),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            current
                                ? Icons.play_arrow_rounded
                                : owned
                                ? Icons.check_circle_rounded
                                : Icons.monetization_on_rounded,
                            size: 26,
                            color: const Color(0xff533512),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            label,
                            style: const TextStyle(color: Color(0xff533512), fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'platformerIntro.controls'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xffb5d2dc), fontSize: 12, height: 1.35),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
