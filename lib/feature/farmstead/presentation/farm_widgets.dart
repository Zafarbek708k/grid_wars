import 'package:flutter/material.dart';
import '../../../core/widgets/buttons/clay_button.dart';
import '../domain/farm_types.dart';
import 'farm_strings.dart';
import 'farm_responsive.dart';

const farmGreen = Color(0xff43846c);
const farmCream = Color(0xfffff7e8);
const farmInk = Color(0xff253f36);

class FarmButton extends StatelessWidget {
  const FarmButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = farmGreen,
    this.enabled = true,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: label,
    child: Opacity(
      opacity: enabled ? 1 : 0.45,
      child: IgnorePointer(
        ignoring: !enabled,
        child: ClayButton(label: label, onTap: onTap, icon: icon, color: color, expand: true, wrapLabel: true),
      ),
    ),
  );
}

class FarmPanel extends StatelessWidget {
  const FarmPanel({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 10 : 22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 14 : 22),
          decoration: BoxDecoration(
            color: farmCream,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 12))],
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: farmInk),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: farmInk),
                ),
                const SizedBox(height: 18),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

IconData animalIcon(AnimalKind k) => switch (k) {
  AnimalKind.duck => Icons.egg_alt,
  AnimalKind.sheep => Icons.cloud,
  AnimalKind.cow => Icons.local_drink,
  AnimalKind.cat => Icons.pets,
  AnimalKind.dog => Icons.shield,
  AnimalKind.bear => Icons.warning_amber_rounded,
};
IconData productIcon(ProductKind k) => switch (k) {
  ProductKind.egg => Icons.egg,
  ProductKind.wool => Icons.cloud,
  ProductKind.milk => Icons.local_drink,
  ProductKind.cage => Icons.grid_3x3,
};

class GoalRow extends StatelessWidget {
  const GoalRow({super.key, required this.goal, required this.value});
  final FarmGoal goal;
  final int value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: FarmLabelValue(
      label: Row(
        children: [
          Icon(value >= goal.count ? Icons.check_circle : Icons.radio_button_unchecked, color: farmGreen, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(goalText(goal), style: const TextStyle(color: farmInk, fontSize: 13)),
          ),
        ],
      ),
      value: Text(
        '${value.clamp(0, goal.count)}/${goal.count}',
        style: const TextStyle(color: farmGreen, fontWeight: FontWeight.w800),
      ),
    ),
  );
}
