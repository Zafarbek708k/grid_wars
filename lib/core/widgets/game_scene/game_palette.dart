import 'package:flutter/material.dart';
import '../../enums/home_screen_apps.dart';

/// Colors sampled from each game's existing library illustration.
class GamePalette {
  const GamePalette(this.accent, this.base, this.paper);
  final Color accent;
  final Color base;
  final Color paper;

  static GamePalette forGame(HomeScreenApps game) => switch (game) {
    HomeScreenApps.sudoku => const GamePalette(Color(0xFFC39DE9), Color(0xFF33243F), Color(0xFFFFECD0)),
    HomeScreenApps.math => const GamePalette(Color(0xFF8DCC92), Color(0xFF203B30), Color(0xFFFFEBD0)),
    HomeScreenApps.nard => const GamePalette(Color(0xFFE5B667), Color(0xFF441D25), Color(0xFFFFEAC7)),
    HomeScreenApps.wordSearch => const GamePalette(Color(0xFFF4A394), Color(0xFF482932), Color(0xFFFFECD2)),
    HomeScreenApps.snake => const GamePalette(Color(0xFFB7DC62), Color(0xFF39224C), Color(0xFFF3E5BF)),
    HomeScreenApps.hangman => const GamePalette(Color(0xFFE5B16D), Color(0xFF30322F), Color(0xFFFFE4B4)),
    HomeScreenApps.chess => const GamePalette(Color(0xFFDCB47C), Color(0xFF302722), Color(0xFFFFEACB)),
    HomeScreenApps.tetris => const GamePalette(Color(0xFF9EB2FF), Color(0xFF252B4D), Color(0xFFE8E4FF)),
    HomeScreenApps.bubbleShooter => const GamePalette(Color(0xFF91DAEF), Color(0xFF24394C), Color(0xFFFFEADC)),
    HomeScreenApps.minesweeper => const GamePalette(Color(0xFFC5DF77), Color(0xFF293C2B), Color(0xFFF3ECC6)),
    HomeScreenApps.oceanSweep => const GamePalette(Color(0xFF7AE3D7), Color(0xFF123C51), Color(0xFFE2F7E9)),
    _ => const GamePalette(Color(0xFFC2BDFA), Color(0xFF2D2942), Color(0xFFFFECD2)),
  };

  /// Preserve selected/error/given-cell colors while adding a solid raised face.
  BoxDecoration tile({Color? color, BoxBorder? border, BorderRadiusGeometry? borderRadius}) {
    final fill = Color.alphaBlend(color ?? Colors.transparent, Color.lerp(base, accent, .16)!);
    return surface(radius: 12).copyWith(
      borderRadius:
          borderRadius ?? (border is Border && !border.isUniform ? BorderRadius.zero : BorderRadius.circular(12)),
      border: border,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(fill, Colors.white, .11)!, fill, Color.lerp(fill, Colors.black, .14)!],
      ),
      boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2, offset: Offset(0, 2))],
    );
  }

  BoxDecoration surface({double radius = 18, bool light = false, bool selected = false}) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: light
          ? [Color.lerp(paper, Colors.white, .25)!, paper, Color.lerp(paper, accent, .27)!]
          : [
              Color.lerp(base, accent, .24)!,
              Color.lerp(base, Colors.black, .05)!,
              Color.lerp(base, Colors.black, .22)!,
            ],
    ),
    border: Border.all(
      color: selected ? accent : (light ? paper : accent.withValues(alpha: .35)),
      width: selected ? 2 : 1,
    ),
    boxShadow: [
      BoxShadow(color: Color.lerp(light ? paper : base, Colors.black, .6)!, offset: const Offset(0, 4)),
      const BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8)),
    ],
  );
}
