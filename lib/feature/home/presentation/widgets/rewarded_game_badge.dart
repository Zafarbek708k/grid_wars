import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// A small raised label rather than a second action inside the game card.
/// Its full tooltip explains the opt-in reward without promising ad availability.
class RewardedGameBadge extends StatelessWidget {
  const RewardedGameBadge({super.key});

  static const gold = Color(0xFFFFD58B);

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'ads.gridDescription'.tr(),
    excludeFromSemantics: true,
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFEDC5), gold, Color(0xFFE5AB58)],
            stops: [0, .52, 1],
          ),
          border: Border.all(color: const Color(0xFFFFF1D6), width: .8),
          boxShadow: const [
            BoxShadow(color: Color(0xFF805526), offset: Offset(0, 2)),
            BoxShadow(color: Color(0x55000000), blurRadius: 7, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ondemand_video_rounded, size: 11, color: Color(0xFF59401E)),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'ads.gridBadge'.tr(),
                  maxLines: 1,
                  style: const TextStyle(color: Color(0xFF493218), fontSize: 8, height: 1.2, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
