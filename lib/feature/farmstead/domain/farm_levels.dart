import 'farm_types.dart';

class FarmLevel {
  final int id, coins, gold, silver;
  final List<int> animals;
  final List<FarmGoal> goals;
  final List<double> bears;
  final double bearRepeat;
  const FarmLevel(
    this.id,
    this.coins,
    this.animals,
    this.goals,
    this.gold,
    this.silver, {
    this.bears = const [],
    this.bearRepeat = 0,
  });
  static FarmLevel byId(int id) => all[id - 1];
  static const all = [
    FarmLevel(1, 80, [2, 0, 0, 0, 0], [FarmGoal('collect', 4, 'egg')], 50, 90),
    FarmLevel(2, 100, [2, 0, 0, 0, 0], [FarmGoal('sell', 6, 'egg')], 90, 140),
    FarmLevel(3, 100, [3, 0, 0, 1, 0], [FarmGoal('collect', 10, 'egg'), FarmGoal('earn', 150)], 100, 160),
    FarmLevel(4, 150, [2, 1, 0, 0, 0], [FarmGoal('sell', 3, 'wool'), FarmGoal('collect', 6, 'egg')], 110, 180),
    FarmLevel(5, 150, [3, 1, 0, 0, 0], [FarmGoal('capture', 1), FarmGoal('collect', 8, 'egg')], 100, 170, bears: [35]),
    FarmLevel(
      6,
      200,
      [3, 0, 0, 0, 1],
      [FarmGoal('capture', 2), FarmGoal('sell', 10, 'egg')],
      140,
      210,
      bears: [30, 70],
    ),
    FarmLevel(7, 200, [2, 0, 1, 0, 0], [FarmGoal('sell', 3, 'milk'), FarmGoal('collect', 6, 'egg')], 140, 220),
    FarmLevel(8, 250, [2, 1, 1, 1, 0], [FarmGoal('earn', 1000)], 170, 260, bears: [45]),
    FarmLevel(
      9,
      300,
      [4, 0, 0, 1, 0],
      [FarmGoal('own', 1, 'sheep'), FarmGoal('collect', 4, 'wool')],
      190,
      290,
      bears: [40],
      bearRepeat: 60,
    ),
    FarmLevel(
      10,
      250,
      [0, 2, 1, 0, 1],
      [FarmGoal('sell', 6, 'wool'), FarmGoal('sell', 4, 'milk')],
      200,
      300,
      bears: [40],
      bearRepeat: 55,
    ),
    FarmLevel(
      11,
      500,
      [3, 2, 1, 0, 0],
      [FarmGoal('sellAnimal', 1, 'duck'), FarmGoal('capture', 2), FarmGoal('earn', 1200)],
      220,
      330,
      bears: [35],
      bearRepeat: 50,
    ),
    FarmLevel(
      12,
      400,
      [3, 2, 1, 1, 1],
      [FarmGoal('earn', 2000), FarmGoal('capture', 4), FarmGoal('own', 1, 'cow')],
      260,
      380,
      bears: [30],
      bearRepeat: 45,
    ),
  ];
}
