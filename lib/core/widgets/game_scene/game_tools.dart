import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/admob_config.dart';
import '../../ads/rewarded_ads_service.dart';
import '../../ads/rewarded_bonus_button.dart';
import '../../ads/rewarded_interstitial_bonus_button.dart';
import '../../enums/home_screen_apps.dart';
import '../../service/storage_service.dart';
import 'game_feedback.dart';

class GameTools extends StatefulWidget {
  const GameTools({
    super.key,
    required this.game,
    this.session,
    this.run,
    this.soundTick,
    required this.limit,
    required this.grant,
    this.small = 1,
    this.large = 3,
    this.options,
    this.bonusFooter,
    this.onOpen,
    this.onClose,
    this.soundEvents,
  }) : assert(session != null || run != null);

  final HomeScreenApps game;
  final StateStreamableSource<Object?>? session;
  final Object? Function()? run;
  final int? soundTick;
  final int Function() limit;
  final ValueChanged<int> grant;
  final int small, large;
  final Widget Function()? options;
  final WidgetBuilder? bonusFooter;
  final VoidCallback? onOpen, onClose;
  final Stream<Object?>? soundEvents;

  @override
  State<GameTools> createState() => _GameToolsState();
}

class _GameToolsState extends State<GameTools> {
  final _audio = GameFeedback();
  StreamSubscription<Object?>? _subscription;
  String get _key => widget.game.artwork.split('/').last.split('.').first;
  String get _soundKey => 'game_sound_$_key';
  late bool _sound = StorageRepository.getBool(_soundKey, defValue: true);
  bool _open = false;
  bool _claimed = false;

  @override
  void initState() {
    super.initState();
    _audio.setEnabled(_sound);
    _subscription = (widget.soundEvents ?? widget.session?.stream)?.listen((_) {
      if (!_open) _audio.play();
    });
  }

  @override
  void didUpdateWidget(GameTools oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_open && widget.soundTick != oldWidget.soundTick) _audio.play();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _panel(bool gifts) async {
    if (_open || widget.session?.isClosed == true) return;
    _open = true;
    _claimed = false;
    widget.onOpen?.call();
    final session = widget.session;
    Object? current() => widget.run?.call() ?? session?.state;
    final snapshot = current();
    bool valid() => mounted && session?.isClosed != true && identical(current(), snapshot);
    try {
      final count = await showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: const Color(0xff162338),
        showDragHandle: true,
        constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.sizeOf(context).height * .85),
        builder: (sheet) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset(widget.game.artwork, width: 46, height: 46, cacheWidth: 144),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        (gifts ? 'sudokuUi.gifts' : 'settings').tr(),
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheet),
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (gifts)
                  _bonuses(sheet, valid)
                else ...[
                  if (widget.options != null) widget.options!(),
                  StatefulBuilder(
                    builder: (_, refresh) => SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        _sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                        color: Colors.lightBlueAccent,
                      ),
                      title: Text('sudokuUi.sound'.tr(), style: const TextStyle(color: Colors.white)),
                      value: _sound,
                      onChanged: (v) {
                        refresh(() => _sound = v);
                        _audio.setEnabled(v);
                        if (v) _audio.play();
                        StorageRepository.putBool(key: _soundKey, value: v);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      if (count == null) return;
      // The SDK can signal a reward before the fullscreen view closes.
      final busy = RewardedAdsService.instance.busy;
      if (busy.value) {
        final done = Completer<void>();
        void check() {
          if (!busy.value && !done.isCompleted) done.complete();
        }

        busy.addListener(check);
        try {
          await done.future;
        } finally {
          busy.removeListener(check);
        }
      }
      if (valid() && count <= widget.limit()) {
        widget.grant(count);
        _audio.play(reward: true);
      }
    } finally {
      _open = false;
      if (mounted && session?.isClosed != true) widget.onClose?.call();
    }
  }

  Widget _bonuses(BuildContext sheet, bool Function() valid) {
    final limit = widget.limit();
    final small = widget.small, large = widget.large;
    final normal = limit >= small && AdMobConfig.enabled;
    final extra = limit >= large && AdMobConfig.rewardedInterstitialId != null;
    bool can(int n) =>
        !_claimed && valid() && sheet.mounted && ModalRoute.of(sheet)?.isCurrent == true && widget.limit() >= n;
    bool earn(int n) {
      if (!can(n)) return false;
      _claimed = true;
      Navigator.pop(sheet, n);
      return true;
    }

    String description(int n) => 'gameBonus.$_key'.tr(namedArgs: {'n': '$n'});
    Widget locked(String type, int count) => ListTile(
      dense: true,
      enabled: false,
      leading: const Icon(Icons.lock_outline_rounded, color: Colors.white54),
      title: Text(type.tr(), style: const TextStyle(color: Colors.white54, fontSize: 12)),
      subtitle: Text(
        description(count),
        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'ads.optional'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 18),
        if (!normal && !extra)
          Text(
            (widget.game == HomeScreenApps.minesweeper ? 'gameBonus.firstMove' : 'gameBonus.later').tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        if (!normal && AdMobConfig.enabled) locked("gameBonus.video", small),
        if (normal)
          RewardedBonusButton(
            color: const Color(0xff22769b),
            showExplanation: false,
            inlineFeedback: true,
            label: "${'gameBonus.video'.tr()} · ${description(small)}",
            isEligible: () => can(small),
            onEarned: () => earn(small),
          ),
        if (!extra && AdMobConfig.rewardedInterstitialId != null) locked("gameBonus.full", large),
        if (extra) ...[
          const SizedBox(height: 12),
          RewardedInterstitialBonusButton(
            label: "${'gameBonus.full'.tr()} · ${description(large)}",
            rewardDescription: description(large),
            isEligible: () => can(large),
            onEarned: () => earn(large),
          ),
        ],
        if (widget.bonusFooter != null) ...[
          const Divider(color: Colors.white24, height: 32),
          widget.bonusFooter!(sheet),
        ],
      ],
    );
  }

  Widget _icon(bool gift) => IconButton(
    tooltip: (gift ? 'sudokuUi.gifts' : 'settings').tr(),
    onPressed: () => _panel(gift),
    icon: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white38),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gift ? const [Color(0xffffce65), Color(0xffcb6428)] : const [Color(0xff5fa5cc), Color(0xff304972)],
        ),
        boxShadow: const [BoxShadow(color: Colors.black38, offset: Offset(0, 3))],
      ),
      child: Icon(gift ? Icons.card_giftcard_rounded : Icons.settings_rounded, color: Colors.white, size: 19),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [_icon(false), if (AdMobConfig.enabled || AdMobConfig.rewardedInterstitialId != null) _icon(true)],
  );
}
