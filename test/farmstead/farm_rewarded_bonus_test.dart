import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grid_wars/core/service/storage_service.dart';
import 'package:grid_wars/feature/farmstead/data/farm_save_repository.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_balance.dart';
import 'package:grid_wars/feature/farmstead/presentation/farm_cubit.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageRepository.getInstance();
  });
  setUp(() async {
    await FarmSaveRepository().waitForWrites();
    await StorageRepository.deleteString(FarmSaveRepository.primary);
    await StorageRepository.deleteString(FarmSaveRepository.backup);
  });

  test('reward coins and the once-per-run receipt survive reopening', () async {
    final first = FarmCubit();
    await first.ready;
    first.start(1);
    first.dismissTutorial();
    first.pause();
    final run = first.engine!.runId;
    final coins = first.engine!.coins;
    final earned = first.engine!.earned;
    expect(first.grantAdBonus(run), isTrue);
    expect(first.grantAdBonus(run), isFalse);
    expect(first.engine!.coins, coins + FarmBalance.rewardedCoins);
    expect(first.engine!.earned, earned, reason: 'A bonus is not market revenue.');
    await first.close();

    final reopened = FarmCubit();
    await reopened.ready;
    reopened.continueRun();
    expect(reopened.engine!.runId, run);
    expect(reopened.engine!.coins, coins + FarmBalance.rewardedCoins);
    expect(reopened.grantAdBonus(run), isFalse);
    await reopened.close();
  });

  test('a pending reward cannot affect a different run or a closed session', () async {
    final cubit = FarmCubit();
    await cubit.ready;
    cubit.start(1);
    cubit.dismissTutorial();
    cubit.pause();
    final oldRun = cubit.engine!.runId;
    cubit.start(1);
    cubit.pause();
    final coins = cubit.engine!.coins;
    expect(cubit.grantAdBonus(oldRun), isFalse);
    expect(cubit.engine!.coins, coins);
    final currentRun = cubit.engine!.runId;
    await cubit.close();
    expect(cubit.grantAdBonus(currentRun), isFalse);
  });
}
