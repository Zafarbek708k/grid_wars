import 'package:grid_wars/core/ads/game_banner_ad.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import '../blocs/sudoku_bloc/sudoku_bloc.dart';
import 'package:grid_wars/core/widgets/game_scene/game_feedback.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/sudoku_number_pad.dart';
import '../widgets/sudoku_rewards_sheet.dart';
import '../widgets/sudoku_settings_sheet.dart';

class Sudoku extends StatefulWidget {
  const Sudoku({super.key});

  @override
  State<Sudoku> createState() => _SudokuState();
}

class _SudokuState extends State<Sudoku> with WidgetsBindingObserver {
  final _feedback = GameFeedback();
  late SudokuState _previous;
  bool _panelOpen = false;

  Future<void> _openPanel(Future<void> Function(BuildContext) open) async {
    if (_panelOpen) return;
    setState(() => _panelOpen = true);
    try {
      await open(context);
    } finally {
      if (mounted) setState(() => _panelOpen = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _previous = context.read<SudokuBloc>().state;
    _feedback.setEnabled(_previous.soundEnabled);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _feedback.setEnabled(state == AppLifecycleState.resumed && context.read<SudokuBloc>().state.soundEnabled);
  }

  void _onChanged(BuildContext context, SudokuState state) {
    final previous = _previous;
    _previous = state;
    _feedback.setEnabled(state.soundEnabled && WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed);
    final won = !previous.isSolved && state.isSolved;
    if (won || state.rewardsReceived > previous.rewardsReceived) {
      _feedback.play(reward: true);
    } else if (state.mistakes > previous.mistakes) {
      _feedback.play(error: true);
    } else if (state.board != previous.board) {
      _feedback.play();
    }
    if (!won) return;
    final bloc = context.read<SudokuBloc>();
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _WinDialog(mistakes: state.mistakes),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GameScene(
    game: HomeScreenApps.sudoku,
    minBodyHeight: 480,
    actions: [
      _ToolbarAction(
        icon: Icons.settings_rounded,
        tooltip: 'settings'.tr(),
        onTap: () => _openPanel(showSudokuSettings),
      ),
      _ToolbarAction(
        icon: Icons.card_giftcard_rounded,
        tooltip: 'sudokuUi.gifts'.tr(),
        gift: true,
        onTap: () => _openPanel(showSudokuRewards),
      ),
      const SizedBox(width: 6),
    ],
    body: BlocConsumer<SudokuBloc, SudokuState>(
      listener: _onChanged,
      builder: (context, state) {
        if (state.board.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: AspectRatio(aspectRatio: 1, child: SudokuGrid(state: state)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (MediaQuery.sizeOf(context).width >= 320 && box.maxHeight >= 610 && !state.isSolved)
                const GameBannerAd(),
              SudokuNumberPad(state: state),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GameAction(
                  game: HomeScreenApps.sudoku,
                  label: LocaleKeys.resetGame.tr(),
                  onTap: () => context.read<SudokuBloc>().add(const ResetGame$SudokuEvent()),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${'gameUi.mistakes'.tr()}: ${state.mistakes}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: state.mistakes > 0 ? const Color(0xFFFFB3BA) : Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        );
      },
    ),
  );
}

class _ToolbarAction extends StatelessWidget {
  const _ToolbarAction({required this.icon, required this.tooltip, required this.onTap, this.gift = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool gift;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    icon: Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gift ? const [Color(0xFFFFDB91), Color(0xFFAD713E)] : const [Color(0xFFAB86D0), Color(0xFF654480)],
        ),
        border: Border.all(color: Colors.white38),
        boxShadow: const [BoxShadow(color: Colors.black38, offset: Offset(0, 3), blurRadius: 3)],
      ),
      child: Icon(icon, color: gift ? const Color(0xFF4E2D32) : Colors.white, size: 18),
    ),
  );
}

class _WinDialog extends StatelessWidget {
  const _WinDialog({required this.mistakes});
  final int mistakes;

  @override
  Widget build(BuildContext context) => GameResultDialog(
    game: HomeScreenApps.sudoku,
    title: LocaleKeys.youWin.tr(),
    details: [GameStat(game: HomeScreenApps.sudoku, label: 'gameUi.mistakes'.tr(), value: '$mistakes')],
    onReplay: () {
      final bloc = context.read<SudokuBloc>();
      final difficulty = bloc.state.difficulty;
      Navigator.of(context).pop();
      bloc.add(NewGame$SudokuEvent(difficulty: difficulty));
    },
  );
}
