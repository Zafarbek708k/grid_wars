import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import '../blocs/puzzle15_bloc/puzzle15_bloc.dart';
import '../widgets/puzzle15_board.dart';
import '../widgets/puzzle15_result_dialog.dart';
import '../widgets/puzzle15_style.dart';

class Puzzle15 extends StatelessWidget {
  const Puzzle15({super.key});

  void _result(BuildContext context, Puzzle15State state) {
    final bloc = context.read<Puzzle15Bloc>();
    final pageNavigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (dialogContext) => Puzzle15ResultDialog(
        moves: state.moves,
        seconds: state.elapsedSeconds,
        onReplay: () {
          Navigator.of(dialogContext).pop();
          if (!bloc.isClosed) bloc.add(const ResetGame$Puzzle15Event());
        },
        onHome: () {
          Navigator.of(dialogContext).pop();
          pageNavigator.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1C3331),
    body: Puzzle15Background(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: ClayBackButton(onTap: () => Navigator.of(context).pop(), color: const Color(0xFF458F7D)),
                  ),
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '15 Puzzle',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: puzzleCream, fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<Puzzle15Bloc, Puzzle15State>(
                listenWhen: (previous, current) => !previous.isSolved && current.isSolved,
                listener: _result,
                builder: (context, state) {
                  if (state.tiles.isEmpty) return const SizedBox.shrink();
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 680 && constraints.maxWidth > constraints.maxHeight;
                      final width = math.min(constraints.maxWidth - 32, wide ? 940.0 : 460.0);
                      final board = Puzzle15Board(
                        state: state,
                        onTap: (index) => context.read<Puzzle15Bloc>().add(TapTile$Puzzle15Event(index: index)),
                      );
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: width),
                            child: wide
                                ? Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _details(context, state),
                                            const SizedBox(height: 20),
                                            _actions(context),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 28),
                                      SizedBox(
                                        width: math.min(width * .5, math.max(230, constraints.maxHeight - 40)),
                                        child: board,
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      _details(context, state),
                                      const SizedBox(height: 24),
                                      board,
                                      const SizedBox(height: 20),
                                      _actions(context),
                                    ],
                                  ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _details(BuildContext context, Puzzle15State state) {
    final correct = state.tiles.asMap().entries.where((e) => e.value != 0 && e.value == e.key + 1).length;
    final total = state.tiles.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/game_cards/fifteenPuzzle.webp',
              width: 82,
              height: 82,
              cacheWidth: 256,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'puzzle15Ui.tagline'.tr(),
                    style: const TextStyle(color: puzzleCream, fontSize: 19, fontWeight: FontWeight.w900, height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'puzzle15Ui.subtitle'.tr(),
                    style: const TextStyle(color: Color(0xFFACC6B6), fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final size in [4, 5, 6]) ...[
              if (size != 4) const SizedBox(width: 10),
              Expanded(child: _sizeChoice(context, size, state.size == size)),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Puzzle15Stat(label: 'puzzle15Ui.moves'.tr(), value: '${state.moves}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Puzzle15Stat(label: 'puzzle15Ui.placed'.tr(), value: '$correct / $total'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: correct / total,
            minHeight: 6,
            backgroundColor: const Color(0xFF102B29),
            color: puzzleTeal,
            semanticsLabel: 'puzzle15Ui.placed'.tr(),
            semanticsValue: '$correct / $total',
          ),
        ),
      ],
    );
  }

  Widget _sizeChoice(BuildContext context, int size, bool selected) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.read<Puzzle15Bloc>().add(SelectSize$Puzzle15Event(size: size)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: puzzleSurface(radius: 14, wood: selected),
          child: Text(
            '$size × $size',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? const Color(0xFF56351F) : puzzleCream,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _actions(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'puzzle15Ui.hint'.tr(),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFFACC6B6), fontSize: 12, height: 1.5),
      ),
      const SizedBox(height: 16),
      Puzzle15Action(
        label: LocaleKeys.resetGame.tr(),
        icon: Icons.shuffle_rounded,
        onTap: () => context.read<Puzzle15Bloc>().add(const ResetGame$Puzzle15Event()),
      ),
    ],
  );
}
