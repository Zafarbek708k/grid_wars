import 'dart:math';

import 'package:flutter/material.dart';
import 'package:grid_wars/feature/settings/presentation/widgets/custom_appbar.dart';

class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.title,
    this.appBarActions = const [],
    required this.body,
    this.icon = Icons.sports_esports_rounded,
    this.accent = const Color(0xFF73DFFF),
    this.appBarHorizontalPadding = 10,
  });

  final String title;
  final List<Widget> appBarActions;
  final Widget body;
  final IconData icon;
  final Color accent;
  final double appBarHorizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101D2B),
      appBar: CustomAppBar(title: title, actions: appBarActions, icon: icon, accent: accent, horizontalPadding: appBarHorizontalPadding),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF101D2B), Color(0xFF1C3444), Color(0xFF101A2A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            transform: GradientRotation(45 * pi / 1.1),
          ),
        ),
        child: SizedBox(width: double.infinity, height: double.infinity, child: body),
      ),
    );
  }
}
