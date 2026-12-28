import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../daily_challenge/domain/services/daily_challenge_service.dart';
import '../../game_stats/domain/services/game_stats_service.dart';
import '../data/farm_save_repository.dart';
import '../domain/farm_engine.dart';
import '../domain/farm_balance.dart';
import '../domain/farm_levels.dart';
import '../domain/farm_types.dart';

/// Revisions are immutable; mutable simulation objects stay inside the engine.
class FarmCubit extends Cubit<int> {
  FarmCubit({FarmSaveRepository? repository}) : repository = repository ?? FarmSaveRepository(), super(0) {
    ready = _initialize();
  }
  final FarmSaveRepository repository;
  late final Future<void> ready;
  bool loading = true, _closing = false;
  Future<void>? _closeFuture;
  int _saveRevision = 0;
  FarmEngine? engine;
  bool inMenu = true, sound = true, vibration = true, saveError = false, saving = false;
  bool tutorial = false, backgrounded = false;
  int unlocked = 1;
  final Map<String, dynamic> results = {};
  final Set<int> tutorials = {};
  Map<String, dynamic>? _resume;
  Future<void> _writes = Future.value();
  double _uiTime = 0, _saveTime = 0;
  double saleCelebrationLeft = 0;
  String? _finishedRun;
  void refresh() {
    if (!isClosed && !_closing) emit(state + 1);
  }

  Future<void> _initialize() async {
    if (repository.hasPendingWrites) await repository.waitForWrites();
    _load();
    loading = false;
    refresh();
  }

  void _load() {
    final j = repository.load();
    if (j == null) return;
    final p = j['progress'] as Map;
    unlocked = p['unlocked'] as int;
    results.addAll(Map<String, dynamic>.from(p['results'] as Map));
    tutorials.addAll((p['tutorials'] as List? ?? []).whereType<int>());
    sound = (j['settings'] as Map)['sound'] as bool;
    vibration = (j['settings'] as Map)['vibration'] as bool;
    _resume = j['activeRun'] == null ? null : Map<String, dynamic>.from(j['activeRun'] as Map);
  }

  bool get canContinue =>
      _resume != null || (engine != null && (engine!.playing || engine!.status == FarmStatus.paused));
  bool get readOnly => loading || _closing || isClosed || repository.futureVersion;
  void start(int id) {
    if (readOnly || id > unlocked || id < 1) return;
    engine = FarmEngine(FarmLevel.byId(id), seed: Random().nextInt(0x7ffffffe) + 1);
    inMenu = false;
    _resume = null;
    _finishedRun = null;
    saleCelebrationLeft = 0;
    tutorial = !tutorials.contains(id);
    if (tutorial) engine!.pause();
    _saveTime = 0;
    refresh();
    unawaited(save());
  }

  void continueRun() {
    if (readOnly) return;
    if (_resume != null) {
      engine = restoreFarm(_resume!);
      _resume = null;
    }
    if (engine == null) return;
    inMenu = false;
    tutorial = false;
    engine!.pause();
    refresh();
  }

  void dismissTutorial() {
    if (engine == null || readOnly) return;
    tutorials.add(engine!.level.id);
    tutorial = false;
    if (!backgrounded) engine!.resume();
    refresh();
    unawaited(save());
  }

  void showHelp() {
    if (readOnly) return;
    engine?.pause();
    tutorial = true;
    refresh();
    unawaited(save());
  }

  void pause() {
    engine?.pause();
    refresh();
    unawaited(save());
  }

  void resume() {
    if (readOnly) return;
    if (!inMenu && !backgrounded) engine?.resume();
    refresh();
  }

  void menu() {
    engine?.pause();
    inMenu = true;
    tutorial = false;
    refresh();
    unawaited(save());
  }

  void tick(double dt) {
    if (readOnly || backgrounded || inMenu || engine == null) return;
    if (saleCelebrationLeft > 0 && engine!.status != FarmStatus.paused) {
      saleCelebrationLeft = max(0, saleCelebrationLeft - dt);
      if (saleCelebrationLeft == 0) refresh();
    }
    if (!engine!.playing) return;
    final hadCargo = engine!.manifest != null;
    final wasRefilling = engine!.refillLeft > 0;
    engine!.tick(dt);
    _uiTime += dt;
    _saveTime += dt;
    if (_uiTime >= 0.1) {
      _uiTime = 0;
      refresh();
    }
    if (engine!.status == FarmStatus.completed || engine!.status == FarmStatus.failed) {
      _finish();
      return;
    }
    if (_saveTime >= 5 || (hadCargo && engine!.manifest == null) || (wasRefilling && engine!.refillLeft == 0)) {
      _saveTime = 0;
      unawaited(save());
    }
  }

  void celebrateSale() {
    saleCelebrationLeft = 1.6;
    refresh();
  }

  void action(void Function(FarmEngine e) command) {
    final e = engine;
    if (e == null || readOnly) return;
    command(e);
    refresh();
    if (e.status == FarmStatus.completed || e.status == FarmStatus.failed) {
      _finish();
    } else {
      unawaited(save());
    }
  }

  void panelAction(void Function(FarmEngine) command) {
    final e = engine;
    if (readOnly || backgrounded || e == null || e.status != FarmStatus.paused) return;
    e.resume();
    action(command);
    e.pause();
    refresh();
  }

  bool canReceiveAdBonus(String runId) {
    final e = engine;
    return !readOnly &&
        !inMenu &&
        !tutorial &&
        e != null &&
        e.runId == runId &&
        e.status == FarmStatus.paused &&
        (e.counters['rewardedBonus'] ?? 0) == 0;
  }

  /// Called only by the SDK's earned-reward callback. The receipt is part of
  /// the existing save, so returning to this run cannot claim it a second time.
  bool grantAdBonus(String runId, {bool large = false}) {
    if (!canReceiveAdBonus(runId)) return false;
    final e = engine!;
    e.coins += large ? FarmBalance.largeRewardedCoins : FarmBalance.rewardedCoins;
    e.count('rewardedBonus');
    // Bonus coins are not market revenue and must not complete sell objectives.
    refresh();
    unawaited(save());
    return true;
  }

  void _finish() {
    final e = engine!;
    if (_finishedRun == e.runId) return;
    _finishedRun = e.runId;
    if (e.status == FarmStatus.completed) {
      final prev = results['${e.level.id}'] as Map?;
      results['${e.level.id}'] = {
        'medal': max(e.medal, (prev?['medal'] as int?) ?? 0),
        'best': min(e.elapsed, (prev?['best'] as num?)?.toDouble() ?? double.infinity),
      };
      unlocked = max(unlocked, min(12, e.level.id + 1));
    }
    refresh();
    unawaited(
      save().then((ok) async {
        if (ok && e.status == FarmStatus.completed) {
          await GameStatsService.recordCompletion('farmstead');
          await DailyChallengeService.notifyGameCompleted('farmstead');
        }
      }),
    );
  }

  Future<bool> save() {
    if (loading) return ready.then((_) => save());
    if (isClosed || repository.futureVersion) return Future.value(false);
    final e = engine;
    final run = e != null && (e.playing || e.status == FarmStatus.paused) ? e.toJson() : _resume;
    // Capture an independent value now, before another simulation step.
    final snapshot = Map<String, dynamic>.from(
      jsonDecode(
            jsonEncode({
              'schemaVersion': 1,
              'contentVersion': 1,
              'savedAt': DateTime.now().toIso8601String(),
              'settings': {'sound': sound, 'vibration': vibration},
              'progress': {'unlocked': unlocked, 'results': results, 'tutorials': tutorials.toList()},
              'activeRun': run,
            }),
          )
          as Map,
    );
    final revision = ++_saveRevision;
    saving = true;
    // Enqueue synchronously in the repository, including saves made by close().
    final result = repository
        .save(snapshot)
        .then<bool>((_) => true, onError: (Object error, StackTrace stack) => false);
    final reported = result.then((ok) {
      if (revision == _saveRevision) {
        saveError = !ok;
        saving = false;
        refresh();
      }
      return ok;
    });
    _writes = reported.then((_) {});
    return reported;
  }

  void toggleSound() {
    if (readOnly) return;
    sound = !sound;
    refresh();
    unawaited(save());
  }

  void toggleVibration() {
    if (readOnly) return;
    vibration = !vibration;
    refresh();
    unawaited(save());
  }

  @override
  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    _closing = true;
    engine?.pause();
    // Do not yield before registering this last snapshot in the shared queue.
    return _closeFuture = save().then((_) async {
      await _writes;
      await super.close();
    });
  }
}
