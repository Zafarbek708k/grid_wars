import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grid_wars/core/service/storage_service.dart';
import 'package:grid_wars/feature/farmstead/data/farm_save_repository.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_engine.dart';
import 'package:grid_wars/feature/farmstead/domain/farm_levels.dart';

Map<String, dynamic> envelope() => {
  'schemaVersion': 1,
  'settings': {'sound': true, 'vibration': false},
  'progress': {'unlocked': 1, 'results': {}, 'tutorials': []},
  'activeRun': FarmEngine(FarmLevel.byId(1)).toJson(),
};
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageRepository.getInstance();
  });
  setUp(() async {
    await StorageRepository.deleteString(FarmSaveRepository.primary);
    await StorageRepository.deleteString(FarmSaveRepository.backup);
  });
  test('broken primary falls back to previous valid envelope', () async {
    final repo = FarmSaveRepository();
    await repo.save(envelope());
    await repo.save(envelope());
    await StorageRepository.putString(FarmSaveRepository.primary, 'broken');
    expect(repo.load()?['schemaVersion'], 1);
  });
  test('invalid field types do not crash and do not overwrite backup', () async {
    final repo = FarmSaveRepository();
    await repo.save(envelope());
    await repo.save(envelope());
    await StorageRepository.putString(FarmSaveRepository.primary, jsonEncode({'schemaVersion': 1, 'progress': 'bad'}));
    expect(repo.load(), isNotNull);
    await repo.save(envelope());
    expect(repo.load(), isNotNull);
  });
  test('future schema prevents overwriting newer progress', () async {
    await StorageRepository.putString(FarmSaveRepository.primary, jsonEncode({'schemaVersion': 99}));
    final repo = FarmSaveRepository();
    expect(repo.load(), isNull);
    expect(repo.futureVersion, isTrue);
    await expectLater(repo.save(envelope()), throwsStateError);
  });
  test('invalid new snapshot cannot replace a valid save', () async {
    final repo = FarmSaveRepository();
    await repo.save(envelope());
    final before = StorageRepository.getString(FarmSaveRepository.primary);
    final bad = envelope();
    (bad['activeRun'] as Map)['coins'] = -5;
    await expectLater(repo.save(bad), throwsFormatException);
    expect(StorageRepository.getString(FarmSaveRepository.primary), before);
  });
}
