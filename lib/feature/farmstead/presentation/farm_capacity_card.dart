import 'package:flutter/material.dart';
import 'farm_widgets.dart';
import 'farm_responsive.dart';

class FarmCapacityCard extends StatelessWidget {
  const FarmCapacityCard({
    super.key,
    required this.title,
    required this.used,
    required this.capacity,
    this.reserved = 0,
    this.subtitle,
    this.icon = Icons.warehouse_rounded,
  });
  final String title;
  final int used, capacity, reserved;
  final String? subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final full = used + reserved >= capacity;
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: full ? const Color(0xffffead9) : const Color(0xffe5eddf),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: full ? const Color(0xffd88d60) : const Color(0xffbbd0bd)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FarmLabelValue(
            label: Row(
              children: [
                Icon(icon, color: full ? Colors.deepOrange : farmGreen, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: farmInk, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            value: Text(
              '$used${reserved > 0 ? '+$reserved' : ''}/$capacity',
              style: const TextStyle(color: farmInk, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: ((used + reserved) / capacity).clamp(0, 1),
              minHeight: 7,
              backgroundColor: Colors.white,
              color: full ? Colors.deepOrange : farmGreen,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 7),
            Text(subtitle!, style: const TextStyle(color: farmInk, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
