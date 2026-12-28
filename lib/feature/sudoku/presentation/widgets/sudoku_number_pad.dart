import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_palette.dart';
import '../blocs/sudoku_bloc/sudoku_bloc.dart';

class SudokuNumberPad extends StatelessWidget {
  const SudokuNumberPad({super.key, required this.state});
  final SudokuState state;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(HomeScreenApps.sudoku);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        primary: false,
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 10,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 6,
          mainAxisSpacing: 8,
          mainAxisExtent: 44,
        ),
        itemBuilder: (context, index) {
          final number = index + 1;
          return Semantics(
            button: true,
            enabled: !state.isSolved,
            label: number == 10 ? 'sudokuUi.erase'.tr() : '$number',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: state.isSolved
                    ? null
                    : () {
                        final bloc = context.read<SudokuBloc>();
                        number == 10 ? bloc.add(const Erase$SudokuEvent()) : bloc.add(InputNumber$SudokuEvent(value: number));
                      },
                child: Container(
                  decoration: palette.surface(light: true, radius: 10),
                  alignment: Alignment.center,
                  child: number == 10
                      ? const Icon(Icons.backspace_outlined, color: Color(0xFF7951B2), size: 20)
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$number',
                            style: const TextStyle(color: Color(0xFF45334F), fontWeight: FontWeight.w900, fontSize: 20),
                          ),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
