# GridArena AdMob formats and placements

Last updated: 2026-12-28

This is the central reference for all configured ad formats. Rewarded bonus
behaviour and consent details are also summarized in
[`ADMOB_REWARDED_SETUP.md`](ADMOB_REWARDED_SETUP.md).

This document records the AdMob IDs supplied for GridArena, where each format
appears, what its fallback does, and what still needs an account/device check.
The app remains playable offline. An unavailable ad never blocks a game.

## App and Android ad unit IDs

The Android App ID and each ad unit ID serve different purposes. The App ID is
already registered in `android/app/src/main/AndroidManifest.xml`:

```text
ca-app-pub-8502761848934138~1183219450
```

| Format | Android production ad unit | Placement |
| --- | --- | --- |
| Rewarded | `ca-app-pub-8502761848934138/6691243148` | Smaller game-specific gifts, listed below |
| Banner | `ca-app-pub-8502761848934138/5924794684` | Daily Challenge, Profile and game screens with enough space |
| Interstitial | `ca-app-pub-8502761848934138/8291937728` | At a result-screen replay/home transition, at most every third result action and no more than once per four minutes per app session |
| Rewarded interstitial | `ca-app-pub-8502761848934138/1200961941` | Larger optional gifts with a reward preview and Skip action |
| Native advanced | `ca-app-pub-8502761848934138/5958464605` | Clearly labelled full-width ad row in Home, after the first six game cards |
| App open | `ca-app-pub-8502761848934138/9706137923` | When returning to the foreground while the Home tab is visible |

The Android Advertising ID permission is present in the main manifest:

```text
com.google.android.gms.permission.AD_ID
```

This matches the Play Console declaration that the release uses advertising ID.
Keep the declaration and merged manifest aligned whenever ad dependencies change.

## Player-facing behaviour

### Rewarded

The player taps a bonus action. The bonus is granted only from the SDK's earned
reward callback and only if the original game/run is still eligible. Closing or
failing to load the ad does not grant anything.

### Rewarded interstitial

Before displaying this ad, the app shows the reward and lets the player
choose **Skip** or **Continue to ad**. Both rewarded formats may occupy the
whole screen. No bonus is tied to a click, banner impression or ordinary
interstitial.

### In-game offers

The gift icon opens the choices. A blocked choice cannot show an ad or grant a reward.
The user can close the panel and continue playing without an ad.

| Game | Rewarded | Rewarded interstitial | Conditions |
| --- | --- | --- | --- |
| Tic Tac Toe and Chess | Undo 1 turn | Undo 2 turns | In bot mode, include the bot's reply. No undo after game over |
| 2048 | Remove 1 smallest tile | Remove 3 smallest tiles | Keep at least one tile. Score stays unchanged |
| Mental | Add 5 seconds | Add 15 seconds | Current question only, up to 25 seconds remaining |
| 15 Puzzle | Undo 1 slide | Undo 3 slides | Restores a previous position and move count |
| Nard | Best of 2 rolls | Best of 4 rolls | One player turn, highest pair total |
| Word Search | Find 1 word | Find 2 words | Only hidden words |
| Minesweeper | Reveal 1 safe cell | Reveal 3 safe cells | After the first move. No flagged cells or automatic chain reveals |
| Hangman | Reveal 1 letter | Reveal 2 letters | Each letter reveals all its occurrences |
| Snake and Tetris | Half speed for 10 s | Half speed for 30 s | Only active game time counts. No stacking |
| Bubble Shooter | Pop 2 lowest bubbles | Pop 6 lowest bubbles | Floating bubbles fall. No score bonus |
| Super Platformer | Add 1 life or 6 blaster shots | Add 3 lives | Up to 9 lives and 12 shots. A pack of 4 shots also costs 3 earned coins offline. |
| Farmstead | 100 coins | 200 coins | Either choice consumes the run's single saved reward |
| Sudoku | Reveal 1 cell, erase wrong numbers or reset mistakes | Reveal 3 cells | Each reward checks the puzzle revision and claim token |

The shared toolbar lives in [GameTools](../lib/core/widgets/game_scene/game_tools.dart).
Each game validates the current position and applies its own rules. Farmstead
and Sudoku have dedicated panels. Ocean Sweep remains inactive in Home.

### Banner

Daily Challenge shows a banner below the daily card and Profile below the header.
The [game viewport](../lib/core/widgets/game_scene/game_scene.dart) keeps a separate
banner lane outside scaled controls on taller screens. Sudoku keeps the lane
between the board and the number pad. Short screens prioritize the play area.
The farm and platformer use HUD gifts without a banner on the playfield.
The 320×50 ad needs enough width and permission to request ads. A failed load
collapses the slot.

### Loading ahead of time

- Home starts one spare banner for the shared 320×50 ad unit. A visible
  placement takes exclusive ownership and starts loading a replacement.
  No hidden ad views are mounted to populate the cache.
- Entering a game from Home or Daily Challenge preloads one rewarded ad and
  one rewarded interstitial. The next eligible bonus tap uses the requested
  format, even if the network has since disconnected. The SDK decides whether
  it can play. The app never downloads a separate video file.
- A tap can wait up to three seconds in total for background preparation,
  including SDK initialization and the current ad load. Explicit consent
  forms are outside that limit. A later success stays available for another
  tap without opening an ad automatically.
- Android monitors the default network and retries on reconnection.
  Preloading checks UMP permission and never opens a consent form. Changing
  privacy settings, memory pressure and leaving the library clear unused ads.
- Unused ads expire locally after 55 minutes, before Google's one-hour limit
  for [rewarded](https://developers.google.com/admob/android/rewarded) and
  [rewarded interstitial](https://developers.google.com/admob/android/rewarded-interstitial)
  ads. The foreground screen checks for missing inventory every five minutes.

### Native advanced

Home uses Google's Flutter native small template in a separate full-width row.
The row is labelled **Advertisement** in the current app language. It is not
styled as a game card or made to look like a playable game. If the device width
is under 320 logical pixels or the request fails, the row is hidden.

### Interstitial

The standard interstitial is never placed over active gameplay. A result dialog
preloads it and the service may show it after the player chooses Replay or Home.
It is frequency-capped in memory for the current app session; if the ad is not
ready, the selected game action runs immediately. Standard interstitials do not
grant an in-game reward.

### App open

The app-open ad is loaded after the main Home navigation is available. It is
considered only after the app returns from the background, while the Home tab is
still selected and no required-update screen is active. It does not show on a
cold launch, over a named game route, or after returning from a game. A missing
ad or consent/network issue is ignored. A 30-minute in-memory cooldown avoids
showing again on rapid background/foreground switches.

## Debug, release, and iOS configuration

Debug and profile builds use Google's official test units, not the production
units. Never click live production ads while testing. `AdMobConfig` keeps the
Android production IDs above and accepts optional `--dart-define` overrides.
The matching keys are listed in `config/admob.example.json`.

The configured iOS production App ID and ad unit IDs have not been supplied.
`AdMobConfig.iosLiveConfigured` is `false`, so production ads stay disabled on
iOS. Debug/profile use Google's iOS test units. Before enabling iOS production,
register the iOS app in AdMob, add its own App ID and separate ad units, and
update the iOS native configuration.

## Code map

- `lib/core/ads/admob_config.dart`: per-format platform/build IDs and validation.
- `lib/core/ads/game_ad_preloader.dart` handles navigation, lifecycle and
  Android connectivity events from `AdNetworkStream.kt`.
- `lib/core/ads/ad_slot.dart` and `ad_loaders.dart` manage ownership,
  concurrent requests, expiry, backoff and late SDK callbacks.
- `lib/core/ads/rewarded_ads_service.dart`: shared lazy SDK setup, UMP consent,
  full-screen exclusivity, rewarded and rewarded-interstitial reward callbacks.
- `lib/core/ads/rewarded_interstitial_bonus_button.dart`: reward explanation,
  explicit opt-in, skip action, and Farmstead bonus result feedback.
- `lib/core/ads/interstitial_ads_service.dart`: standard interstitial preload,
  natural-break placement, frequency cap, and immediate fallback.
- `lib/core/ads/native_home_ad_card.dart`: native template, Home placement,
  attribution label, failure handling, and disposal.
- `lib/core/ads/app_open_ads_service.dart`: background/foreground lifecycle and
  Home/root-route gating.
- `lib/feature/home/presentation/pages/home_screen.dart`: full-width native row
  between Home game-grid sections.
- `android/app/src/main/AndroidManifest.xml`: Android App ID and `AD_ID` permission.
- `assets/translations/{en,ru,uz}.json`: ad labels and rewarded-interstitial
  pre-ad explanation.

## AdMob / Play Console checklist

- Publish the applicable UMP privacy messages for the correct GridArena Android
  App ID. A draft message does not make ad requests eligible.
- Keep the developer website set to `https://zafarbek708k.github.io/` and publish
  the exact publisher line at `https://zafarbek708k.github.io/app-ads.txt`.
- Publish the updated contents of `docs/PRIVACY_POLICY.md` to the hosted
  `https://zafarbek708k.github.io/privacy-policy.html`; editing the project
  Markdown file does not update the public page by itself.
- The publisher line remains:

  ```text
  google.com, pub-8502761848934138, DIRECT, f08c47fec0942fa0
  ```
- In Play Console, declare that the app contains ads and review Data safety,
  target audience, and Advertising ID declarations against the actual SDK setup.
- Wait for app-ads.txt verification and AdMob app readiness/account review. The
  source code cannot confirm either console status.
- Before release, check the final Android merged manifest for `AD_ID` and make
  sure your active artifact matches the Play Console Advertising ID declaration.
- Test with Google's test IDs on supported devices. Verify ad failure, offline
  gameplay, earned reward, skip/early close, app backgrounding during a game,
  and the required-update flow. Do not validate by clicking live ads.
- iOS production remains disabled until its own AdMob IDs and native App ID are
  configured.

## Official format guides

- [Google Mobile Ads Flutter quick start](https://developers.google.com/admob/flutter/quick-start)
- [Rewarded ads](https://developers.google.com/admob/flutter/rewarded)
- [Rewarded interstitial ads](https://developers.google.com/admob/flutter/rewarded-interstitial)
- [Interstitial ads](https://developers.google.com/admob/flutter/interstitial)
- [Native ads](https://developers.google.com/admob/flutter/native)
- [Native templates](https://developers.google.com/admob/flutter/native/templates)
- [App-open ads](https://developers.google.com/admob/flutter/app-open)
- [AdMob policies](https://support.google.com/admob/answer/6128543)

Google requires an intro screen that clearly explains the reward and offers a
skip choice before a rewarded interstitial starts. Native ads must be labelled
and visually distinguished from surrounding content. Follow the linked guides
for current SDK and policy details.

## Verification performed for this change

The implementation uses the already-present `google_mobile_ads` Flutter plugin.
No additional package was needed. This change was not built or launched. Static
Dart analysis is the only requested code check; it cannot verify AdMob account
approval, fill rate, native-platform rendering, or live device behaviour.
