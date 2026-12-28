import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/widgets/buttons/arcade_pressable.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import 'package:grid_wars/feature/platformer/data/levels/levels.dart';
import '../widgets/platformer_intro_scene.dart';
import 'platformer_game_page.dart';

class PlatformerHomeScreen extends StatelessWidget {
  const PlatformerHomeScreen({super.key});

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
                padding: const EdgeInsets.fromLTRB(12, 4, 20, 0),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 48,
                      child: ClayBackButton(onTap: () => Navigator.of(context).pop(), color: const Color(0xFF287681)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'GRIDARENA',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .65),
                            fontSize: 11,
                            letterSpacing: 2.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680 && constraints.maxWidth > constraints.maxHeight;
                    if (wide) {
                      return Row(
                        children: [
                          const Expanded(child: PlatformerIntroScene()),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(width: constraints.maxWidth / 2 - 48, child: _details(context)),
                            ),
                          ),
                        ],
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: (constraints.maxWidth - 40).clamp(280.0, 520.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const AspectRatio(aspectRatio: 1.23, child: PlatformerIntroScene()),
                                _details(context),
                              ],
                            ),
                          ),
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

  Widget _details(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF85D8A0).withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF85D8A0).withValues(alpha: .25)),
          ),
          child: Text(
            'platformerIntro.badge'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFA3E8B3),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                'SUPER',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 9,
                  height: 1,
                ),
              ),
              Text(
                'PLATFORMER',
                style: TextStyle(
                  color: Color(0xFFFFD773),
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  shadows: [
                    Shadow(color: Color(0xFF8E501C), offset: Offset(0, 3)),
                    Shadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 8)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'platformerIntro.subtitle'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFB8CFD4), fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _tag('${platformerLevelBuilders.length} ${'platformerIntro.worlds'.tr()}', const Color(0xFFA3E8B3)),
            _tag('platformerIntro.coins'.tr(), const Color(0xFFFFD773)),
            _tag('platformerIntro.offline'.tr(), const Color(0xFFA5DFFF)),
          ],
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: ArcadePressable(
            radius: 20,
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PlatformerGamePage())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFE49A), Color(0xFFFFC44A), Color(0xFFEDA12C)],
                ),
                border: Border.all(color: const Color(0xFFFFEBB3)),
                boxShadow: const [
                  BoxShadow(color: Color(0xFF9A5B20), offset: Offset(0, 5)),
                  BoxShadow(color: Colors.black38, blurRadius: 22, offset: Offset(0, 12)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 29, color: Color(0xFF533512)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'platformerIntro.start'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF533512), fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 25),
        Text(
          'platformerIntro.controls'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF829DA7), fontSize: 11, height: 1.5),
        ),
      ],
    );
  }

  Widget _tag(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withValues(alpha: .15)),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );
}
