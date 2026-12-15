import 'package:flutter/material.dart';
import '../../../core/router/app_router.dart';
import '../data/farm_save_repository.dart';
import 'farm_strings.dart';
import 'farm_widgets.dart';

class FarmProfileCard extends StatelessWidget {
  const FarmProfileCard({super.key, this.onReturned});
  final VoidCallback? onReturned;
  @override
  Widget build(BuildContext context) {
    final save = FarmSaveRepository().load();
    final progress = save?['progress'] as Map?;
    final results = progress?['results'] as Map? ?? {};
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xff244d40), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cottage_rounded, color: Color(0xffe9d49c)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  farmText('farmProgress'),
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            farmText('unlocked', args: {'n': '${progress?['unlocked'] ?? 1}'}),
            style: const TextStyle(color: Colors.white70),
          ),
          if (results.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final key
                    in results.keys.toList()..sort((a, b) => int.parse(a as String).compareTo(int.parse(b as String))))
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      '${farmText('level', args: {'n': '$key'})}\n${'★' * (results[key]['medal'] as int)} · ${farmTime((results[key]['best'] as num).toDouble())}',
                      style: const TextStyle(color: Color(0xffffdc89), fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          FarmButton(
            label: farmText('title'),
            icon: Icons.play_arrow,
            onTap: () async {
              await Navigator.of(context, rootNavigator: true).pushNamed(AppRouter.farmstead);
              if (context.mounted) onReturned?.call();
            },
          ),
        ],
      ),
    );
  }
}
