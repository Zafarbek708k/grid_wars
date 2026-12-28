import 'farm_types.dart';

class FarmBalance {
  static const rewardedCoins = 100;
  static const largeRewardedCoins = 200;
  static const buy = [100, 500, 1500, 250, 300, 0];
  static const sellAnimal = [50, 250, 750, 125, 150, 150];
  static const prices = [25, 100, 250, 150];
  static const volumes = [1, 2, 3, 6];
  static const production = [12.0, 20.0, 30.0];
  static const capacity = [20, 35, 50];
  static const truckCapacity = [10, 18, 26];
  static const tripSeconds = [12.0, 10.0, 8.0];
  static const wellCapacity = [10, 15, 20];
  static const upgradeCosts = [
    [100, 200],
    [150, 300],
    [200, 400],
  ];
  static int unlock(AnimalKind kind) => [1, 4, 7, 3, 6, 5][kind.index];
}
