import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grid_wars/core/enums/game_item_type_enum.dart';
import '../blocs/x_and_o_bloc/x_o_bloc.dart';
import 'xo_mark.dart';
import 'xo_style.dart';

class XOOptions extends StatelessWidget {
  const XOOptions({super.key, required this.state, required this.onMode, required this.onDifficulty});
  final XOState state;
  final ValueChanged<GameMode> onMode;
  final ValueChanged<BotDifficulty> onDifficulty;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _choice(
              context,
              'xoUi.friend'.tr(),
              Icons.people_alt_rounded,
              state.mode == GameMode.friend,
              () => onMode(GameMode.friend),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _choice(
              context,
              'xoUi.bot'.tr(),
              Icons.smart_toy_rounded,
              state.mode == GameMode.bot,
              () => onMode(GameMode.bot),
            ),
          ),
        ],
      ),
      if (state.mode == GameMode.bot) ...[
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < BotDifficulty.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _choice(
                  context,
                  (BotDifficulty.values[i] == BotDifficulty.easy ? 'xoUi.easy' : 'xoUi.hard').tr(),
                  BotDifficulty.values[i] == BotDifficulty.easy ? Icons.spa_rounded : Icons.bolt_rounded,
                  state.botDifficulty == BotDifficulty.values[i],
                  () => onDifficulty(BotDifficulty.values[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    ],
  );

  Widget _choice(BuildContext context, String label, IconData icon, bool selected, VoidCallback tap) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: xoSurface(light: selected, radius: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? const Color(0xFF68436C) : xoLavender),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: selected ? const Color(0xFF68436C) : xoCream,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class XOStatus extends StatelessWidget {
  const XOStatus({super.key, required this.state});
  final XOState state;

  @override
  Widget build(BuildContext context) {
    final draw = state.winner == 'Draw';
    final winner = state.winner == 'O' && state.mode == GameMode.bot ? 'xoUi.botName'.tr() : state.winner ?? '';
    final message = state.isGameOver
        ? (draw ? 'xoUi.draw'.tr() : 'xoUi.wins'.tr(namedArgs: {'player': winner}))
        : state.isBotTurn
        ? 'xoUi.thinking'.tr()
        : 'xoUi.turn'.tr(namedArgs: {'player': state.currentPlayer.name});
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _player(GameItemTypeEnum.x, 'xoUi.playerX'.tr())),
            const SizedBox(width: 12),
            Expanded(
              child: _player(GameItemTypeEnum.o, (state.mode == GameMode.bot ? 'xoUi.botName' : 'xoUi.playerO').tr()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: (state.isGameOver ? const Color(0xFFBFE3A9) : xoLavender).withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (state.isGameOver ? const Color(0xFFBFE3A9) : xoLavender).withValues(alpha: .25),
              ),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: state.isGameOver ? const Color(0xFFD4F4BE) : xoCream,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _player(GameItemTypeEnum item, String name) {
    final active = !state.isGameOver && state.currentPlayer == item;
    final won = state.isGameOver && state.winner == item.name;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: xoSurface(radius: 16, accent: active || won ? (item.isX ? xoRed : xoBlue) : null),
      child: Column(
        children: [
          SizedBox.square(dimension: 38, child: XOMark(item: item)),
          const SizedBox(height: 6),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active || won ? xoCream : const Color(0xFFB5A7C5),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
