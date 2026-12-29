import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../domain/services/platformer_wallet.dart';
import 'character_sprite.dart';

Color heroAccent(RunnerHero hero) => switch (hero) {
  RunnerHero.pilot => const Color(0xff73e6fe),
  RunnerHero.fox => const Color(0xffffb05e),
  RunnerHero.robot => const Color(0xff96f6ba),
};

class HeroPicker extends StatelessWidget {
  const HeroPicker({super.key, required this.wallet, required this.preview, required this.onSelect});
  final PlatformerWallet wallet;
  final RunnerHero preview;
  final ValueChanged<RunnerHero> onSelect;

  @override
  Widget build(BuildContext context) =>
      Row(children: [for (final hero in RunnerHero.values) Expanded(child: _card(hero))]);

  Widget _card(RunnerHero hero) {
    final chosen = preview == hero;
    final accent = heroAccent(hero);
    final owned = wallet.owns(hero);
    final equipped = wallet.selected == hero;
    return Semantics(
      button: true,
      selected: chosen,
      child: GestureDetector(
        onTap: () => onSelect(hero),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          padding: const EdgeInsets.fromLTRB(5, 6, 5, 9),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -.45),
              radius: .98,
              colors: [
                accent.withValues(alpha: chosen ? .40 : .15),
                const Color(0xff102c40),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(width: 2, color: chosen ? accent : Colors.white12),
            boxShadow: [
              const BoxShadow(color: Color(0xff071a29), offset: Offset(0, 4)),
              if (chosen) BoxShadow(color: accent.withValues(alpha: .16), blurRadius: 16),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: CharacterSprite(
                      sheet: hero == RunnerHero.pilot ? CharacterSheet.hero : CharacterSheet.crew,
                      size: const Size(62, 66),
                      frame: hero == RunnerHero.robot ? 8 : 0,
                      facingLeft: false,
                    ),
                  ),
                  if (!owned || equipped)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Icon(
                        equipped ? Icons.check_circle_rounded : Icons.lock_rounded,
                        size: 15,
                        color: equipped ? accent : Colors.white60,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'runner.${hero.name}'.tr(),
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!owned) const Icon(Icons.monetization_on_rounded, size: 14, color: Colors.amber),
                    Text(
                      owned ? (equipped ? 'runner.active' : 'runner.owned').tr() : ' ${hero.price}',
                      style: TextStyle(color: owned ? accent : Colors.amber, fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
