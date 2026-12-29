# GridArena AdMob placements

## Player experience

- Home uses the same raised 3D style for all game cards. Only the separate
  native ad row carries an advertising label.
- The [in-game offers table](ADMOB_AD_FORMATS.md#in-game-offers) documents
  both reward sizes and game-specific limits.
- Farmstead's gift menu offers 100 or 200 coins once per run. The game saves
  the claim with the farm. Coins from ads never count as sales.
- Sudoku offers one or three cells, clearing wrong numbers or resetting the
  mistake counter. Changing the puzzle invalidates old claims.
- Banners have their own space on Daily Challenge, Profile and supported
  game screens. Failed ads collapse without granting rewards.
- [Preloading](ADMOB_AD_FORMATS.md#loading-ahead-of-time) starts on Home for
  banners and at game entry for both rewarded formats. A ready ad may work
  after the device disconnects. Offline playback depends on the SDK.
- Rewarded interstitials explain the bonus and offer a Skip action before
  showing an ad.
- **Native advanced:** a clearly labelled full-width native-template ad row is
  inserted between sections of the Home game grid. Failed requests collapse.
- **Interstitial:** can appear at a replay/Home choice on a result screen, only
  at most every third result action and once per four minutes. If it is not
  ready, the player's selected action continues immediately.
- **App open:** considered only on background-to-foreground return when the
  Home tab is selected. It is skipped while a game route or required update is
  visible, and is never shown on a cold launch.
- Starting, resuming, and finishing games never depends on the ad SDK or internet.
  Loading/consent failures leave normal gameplay available. Closing an ad without
  an earned-reward callback does not grant a bonus.
- Only one full-screen ad or privacy flow can run at once. Background loads
  can run concurrently. A second tap cannot duplicate a reward.
- Loading is bounded. Once native fullscreen content is visible, its dismissal
  controls the flow. No timeout permits another ad over content still showing.
- UMP consent information is refreshed silently after the first frame.
  Each new ad request checks UMP permission. **Profile** exposes required
  privacy choices. The refresh never delays the app or presents forms by itself. Nothing
  initializes or displays the Mobile Ads SDK from `main()`, splash, or
  application-start callbacks.

## IDs and release configuration

The provided Android **App ID** is already present in `AndroidManifest.xml`:

```text
ca-app-pub-8502761848934138~1183219450
```

The Android **Rewarded ad unit ID** is configured in `AdMobConfig`:

```text
ca-app-pub-8502761848934138/6691243148
```

Android Banner ad unit: `ca-app-pub-8502761848934138/5924794684`.
`ADMOB_ANDROID_BANNER_ID` / `ADMOB_IOS_BANNER_ID` can override banner units.
Debug/profile use Google test banner units; iOS production remains disabled.
The banner uses the same SDK initialization and UMP gate, and never opens a
consent form automatically. The gift/privacy flow collects any required choice.

The additional Android release units are:

| Format | ID | Configuration key |
| --- | --- | --- |
| Interstitial | `ca-app-pub-8502761848934138/8291937728` | `ADMOB_ANDROID_INTERSTITIAL_ID` |
| Rewarded interstitial | `ca-app-pub-8502761848934138/1200961941` | `ADMOB_ANDROID_REWARDED_INTERSTITIAL_ID` |
| Native advanced | `ca-app-pub-8502761848934138/5958464605` | `ADMOB_ANDROID_NATIVE_ID` |
| App open | `ca-app-pub-8502761848934138/9706137923` | `ADMOB_ANDROID_APP_OPEN_ID` |

`config/admob.example.json` lists all Dart define names. Debug/profile use
Google's official test units. iOS release ads remain disabled until separate
iOS production IDs and an iOS App ID are configured.

One rewarded unit can serve the bonus placements; the promised in-game reward is
applied only from `onUserEarnedReward`.

`AdMobConfig` always uses Google's rewarded test units for debug/profile builds.
Production never falls back to a test unit. Without a valid production unit ID,
the bonus buttons stay hidden and all games work normally.

Normal Android release builds use this production unit without additional flags:

```sh
flutter build appbundle --release
```

For an optional CI/build override, copy `config/admob.example.json` to
`config/admob.json` and supply that file:

```sh
flutter build appbundle --release --dart-define-from-file=config/admob.json
```

These commands are documentation only; no build was performed for this change.
The IDs are public identifiers, not secrets. The same configuration may instead
be supplied through `--dart-define=ADMOB_ANDROID_REWARDED_ID=...` in CI.
An explicitly empty or invalid override disables release bonus buttons safely.

### iOS

`Info.plist` includes Google's iOS sample App ID so native registration cannot
encounter the previously missing `GADApplicationIdentifier`.
Debug builds use iOS test ads. **iOS production ads are disabled.** Before enabling:

1. Register the iOS app in AdMob; do not reuse an Android App ID/ad-unit ID.
2. Replace `GADApplicationIdentifier` with the real iOS App ID.
3. Set the separate iOS rewarded ID and change `AdMobConfig.iosLiveConfigured`
   to `true` after the native ID is configured.
4. Follow Google's current iOS configuration instructions, including any required
   attribution entries. Use Xcode/SPM's normal package resolution on the next
   native build; no CocoaPods commands are required by this change.

## AdMob and store settings

- Current privacy-policy URL: `https://zafarbek708k.github.io/privacy-policy.html`.
  Source: `docs/PRIVACY_POLICY.md`. Profile also links to this policy and support.
- Publish required consent messages under AdMob **Privacy & messaging**. UMP
  decides whether a form and privacy-options entry point are required.
- The app applies general-audience ad content filtering, child age treatment,
  and non-personalized ad requests for all players, conservatively covering its
  family audience. No ATT permission request is added by this implementation.
- The verified hosting endpoint is
  `https://zafarbek708k.github.io/app-ads.txt`. Keep Play's developer website linked
  to `https://zafarbek708k.github.io/`.
- Before publishing an ads-enabled release, update the store's **Contains ads**,
  audience/data-safety declarations as applicable, and point Privacy Policy URL
  to the policy above. The old Google Sites policy is not edited by this project.

## Consent configuration and debug diagnostics

An Android debug log reported **no form(s) configured for the input app ID**.
Create and **publish** the applicable message in AdMob Privacy & messaging,
selecting **GridArena (Android)** and the privacy-policy URL above. A draft or a
message associated with another App ID will not configure this app.

This is a server-side setting; reinstalling the same package alone does not
publish that message. Production requests continue to require UMP permission.
When a refresh fails, the SDK's own `canRequestAds()` result may reuse a valid
previous decision, as in Google's documented flow.

For local consent testing, optional Dart defines are available:

```json
{
  "ADMOB_TEST_DEVICE_IDS": "YOUR-UMP-TEST-DEVICE-HASH",
  "ADMOB_DEBUG_GEOGRAPHY": "eea"
}
```

Use the hash printed in the device's UMP log. These settings are ignored in
release builds. An EEA test location requires a registered test identifier and
a published message; it does not fix an unconfigured publisher account.

Debug failures now show the actual phase and SDK error in the snackbar (bounded
in size) and log the full diagnostic with the prefix `[GridArena Ads]`.
Production retains localized player-facing errors. A missing native plugin is
reported separately; after adding a native plugin, stop and reinstall the app
rather than relying on hot reload. No launch was performed by this change.

See `docs/ADMOB_RELEASE_STATUS.md` for completed work and remaining console,
account-owner, iOS, and device-verification tasks.

## Source map

- `lib/core/ads/admob_config.dart`: platform/build gating and ID validation.
- `lib/core/ads/ad_privacy.dart`: bounded UMP updates, consent, privacy options.
- `lib/core/ads/rewarded_ads_service.dart`: lazy initialization, load/show, rewards,
  exclusive fullscreen flow, errors, and resource disposal.
- `lib/core/ads/rewarded_bonus_button.dart`: explicit, localized opt-in control.
- `lib/core/ads/interstitial_ads_service.dart`: rate-limited result transitions.
- `lib/core/ads/rewarded_interstitial_bonus_button.dart`: explicit reward and skip prompt.
- `lib/core/ads/native_home_ad_card.dart`: labelled native Home-grid ad row.
- `lib/core/ads/app_open_ads_service.dart`: safe Home-only foreground handling.
- `lib/core/ads/ad_privacy_options.dart`: Profile privacy entry point.
- Farmstead Cubit and Sudoku Bloc: reward validation against the original run.

Native SDK startup and ad rendering require device verification before shipping;
static Dart analysis cannot establish that native SDK behavior is crash-free.
The application and tests were not launched during this implementation.

## Provider documentation

- https://developers.google.com/admob/flutter/quick-start
- https://developers.google.com/admob/flutter/rewarded
- https://developers.google.com/admob/flutter/privacy
- https://developers.google.com/admob/flutter/targeting
