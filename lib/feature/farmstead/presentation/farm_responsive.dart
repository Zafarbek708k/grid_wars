import 'package:flutter/material.dart';

/// Values move below their label instead of squeezing large localized text.
class FarmLabelValue extends StatelessWidget {
  const FarmLabelValue({super.key, required this.label, required this.value});
  final Widget label, value;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked = constraints.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(14) > 18;
      if (stacked) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [label, const SizedBox(height: 4), value],
        );
      }
      return Row(
        children: [
          Expanded(child: label),
          const SizedBox(width: 10),
          Flexible(child: value),
        ],
      );
    },
  );
}

/// HUD and toolbar can scroll independently, leaving room for the farm canvas.
class FarmScrollRegion extends StatelessWidget {
  const FarmScrollRegion({super.key, required this.maxHeight, required this.child});
  final double maxHeight;
  final Widget child;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: maxHeight),
    child: SingleChildScrollView(primary: false, child: child),
  );
}
