import 'package:easy_localization/easy_localization.dart';
import '../domain/farm_types.dart';

String farmText(String key, {Map<String, String> args = const {}}) => 'farmstead.$key'.tr(namedArgs: args);
String animalName(AnimalKind kind) => farmText('animals.${kind.name}');
String productName(ProductKind kind) => farmText('products.${kind.name}');
String farmTime(double seconds) {
  final s = seconds.floor();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

String goalText(FarmGoal goal) => farmText(
  'goals.${goal.type}',
  args: {
    'count': '${goal.count}',
    'item': goal.kind == null
        ? ''
        : (goal.type == 'own' || goal.type == 'sellAnimal')
        ? animalName(AnimalKind.values.byName(goal.kind!))
        : productName(ProductKind.values.byName(goal.kind!)),
  },
);
