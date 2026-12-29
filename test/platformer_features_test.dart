import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/core/service/storage_service.dart';
import 'package:grid_wars/feature/platformer/config/game_config.dart';
import 'package:grid_wars/feature/platformer/data/levels/levels.dart';
import 'package:grid_wars/feature/platformer/domain/entities/player_model.dart';
import 'package:grid_wars/feature/platformer/domain/entities/turtle_model.dart';
import 'package:grid_wars/feature/platformer/domain/physics/blaster.dart';
import 'package:grid_wars/feature/platformer/domain/services/platformer_wallet.dart';
import 'package:grid_wars/feature/platformer/presentation/controllers/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageRepository.getInstance();
  });
  setUp(() async => (await SharedPreferences.getInstance()).clear());

  test('unlock is permanent, equipped hero is restored and selection is free', () {
    final wallet = PlatformerWallet();
    expect(wallet.equip(RunnerHero.fox), isFalse);
    for (int i = 0; i < RunnerHero.fox.price; i++) {
      wallet.collect();
    }
    expect(wallet.equip(RunnerHero.fox), isTrue);
    final restored = PlatformerWallet();
    expect(restored.balance, 0);
    expect(restored.earned, RunnerHero.fox.price);
    expect(restored.selected, RunnerHero.fox);
    expect(restored.equip(RunnerHero.pilot), isTrue);
    expect(restored.equip(RunnerHero.fox), isTrue);
    expect(restored.balance, 0);
  });

  test('shots persist, refills respect the cap and spending cannot go negative', () {
    final wallet = PlatformerWallet();
    expect(wallet.buyAmmo(), isFalse);
    expect(wallet.rewardAmmo(), isTrue);
    expect(wallet.rewardAmmo(), isFalse);
    for (int i = 0; i < 9; i++) {
      expect(wallet.useShot(), isTrue);
    }
    expect(wallet.useShot(), isFalse);
    expect(PlatformerWallet().ammo, 0);
    for (int i = 0; i < 3; i++) {
      wallet.collect();
    }
    expect(wallet.buyAmmo(), isTrue);
    expect(PlatformerWallet().ammo, 4);
    expect(PlatformerWallet().balance, 0);
  });

  test('a pulse defeats one turtle, respects cooldown and cannot cross a pipe', () {
    final wallet = PlatformerWallet();
    final level = platformerLevelBuilders[1]();
    final gun = Blaster();
    final player = PlayerModel(x: 100, y: 304);
    final front = TurtleModel(id: 'first', x: 210, y: 312);
    final back = TurtleModel(id: 'second', x: 320, y: 312);
    level.turtles
      ..clear()
      ..addAll([back, front]);
    expect(gun.fire(player, wallet), isTrue);
    expect(gun.fire(player, wallet), isFalse);
    expect(gun.advance(.4, level), 1);
    expect(front.defeated, isTrue);
    expect(back.defeated, isFalse);
    player.x = 385;
    back.x = 536;
    gun.fire(player, wallet);
    expect(gun.advance(.4, level), 0);
    expect(back.defeated, isFalse);
    expect(gun.pulses, isEmpty);
    player
      ..direction = PlayerDirection.left
      ..x = 597;
    gun.fire(player, wallet);
    expect(gun.advance(.15, level), 1);
    expect(wallet.ammo, 0);
  });

  test('stick speed scales with the hero and pause cancels held movement and shots', () {
    final wallet = PlatformerWallet();
    for (int i = 0; i < RunnerHero.fox.price; i++) {
      wallet.collect();
    }
    wallet.equip(RunnerHero.fox);
    final game = GameController(wallet: wallet)
      ..startGame()
      ..steer(-.5);
    addTearDown(game.dispose);
    expect(game.player.velocityX, closeTo(-GameConfig.playerSpeed * .56, .001));
    game.fireDown();
    game.pauseGame();
    game.steer(1);
    game.fireDown();
    game.resumeGame();
    expect(game.player.velocityX, 0);
    expect(wallet.ammo, 2);
    game.player.lives = 0;
    game.restartLevel();
    expect(game.player.lives, 3);
    expect(game.blaster.pulses, isEmpty);
    expect(wallet.ammo, 2);
  });

  test('each patrol stays on a platform and later levels increase pressure', () {
    int previousCount = 0;
    int previousTime = 300;
    for (final (index, build) in platformerLevelBuilders.indexed) {
      final level = build();
      expect(level.turtles.length, greaterThan(previousCount));
      expect(GameConfig.levelTimes[index], lessThan(previousTime));
      for (final turtle in level.turtles) {
        expect(
          level.platforms.any(
            (platform) =>
                platform.top == turtle.y + turtle.height &&
                platform.left <= turtle.patrolStart &&
                platform.right >= turtle.patrolEnd,
          ),
          isTrue,
          reason: '${level.id} ${turtle.id}',
        );
      }
      previousTime = GameConfig.levelTimes[index];
      previousCount = level.turtles.length;
    }
  });

  testWidgets('the hero must jump over stairs and can run once clear', (tester) async {
    final game = GameController(vsync: const TestVSync())..startGame();
    addTearDown(game.dispose);
    final step = game.level.platforms.firstWhere((p) => p.id == 'stair_1');
    game.player
      ..x = step.x - game.player.width - 1
      ..isGrounded = true;
    game.onRightDown();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.player.right, step.left);
    game.jump();
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(game.player.right, greaterThan(step.left));
    expect(game.player.bottom, lessThan(step.top));
  });

  testWidgets('Orbit absorbs one hit and renews armor on a fresh level', (tester) async {
    final wallet = PlatformerWallet();
    for (int i = 0; i < RunnerHero.robot.price; i++) {
      wallet.collect();
    }
    wallet.equip(RunnerHero.robot);
    final game = GameController(vsync: const TestVSync(), wallet: wallet)..startGame();
    addTearDown(game.dispose);
    await tester.pump();
    game.player.x = game.level.turtles.first.x;
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.player.lives, 3);
    expect(game.armored, isFalse);
    expect(game.player.isInvulnerable, isTrue);
    game.nextLevel();
    expect(game.armored, isTrue);
  });

  testWidgets('a level pickup and block reward are banked once before restart', (tester) async {
    final game = GameController(vsync: const TestVSync())..startGame();
    addTearDown(game.dispose);
    await tester.pump();
    final coin = game.level.coins.first;
    game.player
      ..x = coin.x
      ..y = coin.y;
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.coins, 1);
    game.player
      ..x = 200
      ..y = 281
      ..velocityY = -200;
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.coins, 2);
    game.restartLevel();
    expect(game.coins, 0);
    expect(PlatformerWallet().balance, 2);
  });
}
