import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grid_wars/core/service/storage_service.dart';

enum RunnerHero {
  pilot(0),
  fox(12),
  robot(24);

  const RunnerHero(this.price);
  final int price;
  double get speedFactor => this == fox ? 1.12 : 1;
}

/// One record keeps the spend, unlock and equipped hero together. A run
/// receives this same wallet from the lobby, including across level retries.
class PlatformerWallet {
  static const _key = 'platformer_wallet_v1';
  static const packCost = 3;
  static const packSize = 4;
  static const adShots = 6;
  static const capacity = 12;

  int _balance = 0;
  int _earned = 0;
  int _ammo = 3;
  RunnerHero _selected = RunnerHero.pilot;
  final _owned = {RunnerHero.pilot};

  int get balance => _balance;
  int get earned => _earned;
  int get ammo => _ammo;
  RunnerHero get selected => _selected;
  bool owns(RunnerHero hero) => _owned.contains(hero);
  bool get canBuyAmmo => _ammo + packSize <= capacity && _balance >= packCost;
  bool get canEarnAmmo => _ammo + adShots <= capacity;

  PlatformerWallet() {
    final raw = StorageRepository.getString(_key);
    if (raw.isEmpty) return;
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return;
      int read(String key, int fallback) {
        final n = data[key];
        return n is int && n >= 0 ? n : fallback;
      }

      _balance = read('balance', 0);
      _earned = read('earned', _balance);
      _ammo = read('ammo', _ammo).clamp(0, capacity);
      final owned = data['owned'];
      for (final hero in RunnerHero.values) {
        if (owned is List && owned.contains(hero.name)) _owned.add(hero);
        if (owns(hero) && data['selected'] == hero.name) _selected = hero;
      }
    } on FormatException {
      debugPrint('Platformer wallet data could not be read.');
    }
  }

  void collect() {
    _earned++;
    _balance++;
    _save();
  }

  bool equip(RunnerHero hero) {
    if (!owns(hero)) {
      if (_balance < hero.price) return false;
      _balance -= hero.price;
      _owned.add(hero);
    }
    _selected = hero;
    _save();
    return true;
  }

  bool buyAmmo() {
    if (!canBuyAmmo) return false;
    _balance -= packCost;
    _ammo += packSize;
    _save();
    return true;
  }

  bool rewardAmmo() {
    if (!canEarnAmmo) return false;
    _ammo += adShots;
    _save();
    return true;
  }

  bool useShot() {
    if (_ammo <= 0) return false;
    _ammo--;
    _save();
    return true;
  }

  void _save() {
    // SharedPreferences updates its in-memory state synchronously. Initiate
    // the native write on pickup, even if the player immediately exits.
    final save = StorageRepository.putString(
      _key,
      jsonEncode({
        'earned': _earned,
        'balance': _balance,
        'ammo': _ammo,
        'selected': _selected.name,
        'owned': _owned.map((hero) => hero.name).toList(),
      }),
    );
    unawaited(
      save?.catchError((Object error) {
        debugPrint('Platformer wallet write failed: $error');
        return false;
      }),
    );
  }
}
