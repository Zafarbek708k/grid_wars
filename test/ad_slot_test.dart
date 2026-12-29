import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grid_wars/core/ads/ad_slot.dart';

class _TestAd extends Ad {
  _TestAd() : super(adUnitId: 'test');

  int disposals = 0;

  @override
  Future<void> dispose() async {
    disposals++;
  }
}

void main() {
  late AdSlot<_TestAd> slot;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026);
    slot = AdSlot<_TestAd>(clock: () => now);
  });
  tearDown(() => slot.clear());

  test('home and an opening game share a single banner request and only one widget takes it', () async {
    final pending = Completer<_TestAd?>();
    final ad = _TestAd();
    var requests = 0;
    Future<_TestAd?> load() {
      requests++;
      return pending.future;
    }

    final home = slot.fill(load);
    final game = slot.fill(load, retry: true);
    expect(requests, 1);
    expect(slot.ready, isFalse);
    pending.complete(ad);
    await Future.wait([home, game]);
    await slot.fill(load);
    expect(requests, 1);
    expect(slot.take(), same(ad));
    expect(slot.take(), isNull);
    slot.clear();
    expect(ad.disposals, 0);
    await ad.dispose();
  });

  test('clearing while loading discards a late ad without touching the new request', () async {
    final pending = Completer<_TestAd?>();
    final lateAd = _TestAd();
    final current = _TestAd();
    final old = slot.fill(() => pending.future);
    slot.clear();
    await slot.fill(() async => current);
    pending.complete(lateAd);
    await old;
    expect(lateAd.disposals, 1);
    expect(slot.take(), same(current));
    await current.dispose();
  });

  test('expired inventory is never transferred even if the expiration timer was suspended', () async {
    final ad = _TestAd();
    await slot.fill(() async => ad);
    now = now.add(const Duration(minutes: 54));
    expect(slot.ready, isTrue);
    now = now.add(const Duration(minutes: 1));
    expect(slot.take(), isNull);
    slot.clear();
    expect(ad.disposals, 1);
  });

  test('failed loads back off but a reconnect can request immediately', () async {
    var requests = 0;
    Future<_TestAd?> load() async => ++requests == 1 ? null : _TestAd();
    await slot.fill(load);
    await slot.fill(load);
    expect(requests, 1);
    await slot.fill(load, retry: true);
    expect(requests, 2);
    expect(slot.ready, isTrue);
  });

  test('two reward formats can be refilled and cleared independently', () async {
    final other = AdSlot<_TestAd>();
    addTearDown(other.clear);
    final first = _TestAd();
    final second = _TestAd();
    await slot.fill(() async => first);
    await other.fill(() async => second);
    expect(slot.take(), same(first));
    await first.dispose();
    await slot.fill(() async => _TestAd());
    slot.clear();
    expect(other.ready, isTrue);
    other.clear();
    expect(first.disposals, 1);
    expect(second.disposals, 1);
  });
}
