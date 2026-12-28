import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_palette.dart';
import '../../domain/entities/sudoku_difficulty.dart';
import '../blocs/sudoku_bloc/sudoku_bloc.dart';
import 'sudoku_sheet.dart';

Future<void> showSudokuSettings(BuildContext context) async {
  final bloc = context.read<SudokuBloc>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(value: bloc, child: const _Settings()),
  );
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) => BlocBuilder<SudokuBloc, SudokuState>(
    builder: (context, state) {
      final palette = GamePalette.forGame(HomeScreenApps.sudoku);
      return SudokuSheet(
        title: 'settings'.tr(),
        icon: Icons.tune_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(state.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: palette.accent),
              title: Text(
                'sudokuUi.sound'.tr(),
                style: TextStyle(color: palette.paper, fontWeight: FontWeight.w800),
              ),
              subtitle: Text('sudokuUi.soundDescription'.tr(), style: const TextStyle(color: Colors.white60, fontSize: 12)),
              value: state.soundEnabled,
              activeTrackColor: palette.accent,
              onChanged: (value) => context.read<SudokuBloc>().add(SetSound$SudokuEvent(value)),
            ),
            const Divider(color: Colors.white12, height: 32),
            Text(
              'sudokuUi.difficulty'.tr(),
              style: TextStyle(color: palette.paper, fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text('sudokuUi.difficultyDescription'.tr(), style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.5)),
            const SizedBox(height: 12),
            for (final difficulty in SudokuDifficulty.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      if (state.difficulty == difficulty) return;
                      context.read<SudokuBloc>().add(NewGame$SudokuEvent(difficulty: difficulty));
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: palette.surface(radius: 14, selected: state.difficulty == difficulty),
                      child: Row(
                        children: [
                          Icon(
                            state.difficulty == difficulty ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: palette.accent,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'gameUi.${difficulty.name}'.tr(),
                              style: TextStyle(color: palette.paper, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
