# Farmstead in GridArena

Farmstead is an original offline farm management mini-game, inspired by the genre described in [the technical task](FARM_GAME_TECHNICAL_TASK_UZ.md). It does not reuse Farm Frenzy code, names, illustrations or audio.

## Playing

1. Open **Farmstead** from the first tile in GridArena's Home grid. Choose an unlocked level, review the goals and start.
2. Dismiss the level tutorial. Six grass patches and ten water units are available initially.
3. Tap empty ground to plant grass: one patch costs one water unit and provides three meals. Ducks, sheep and cows eat automatically when hungry.
4. Tap products to put them in the warehouse. Ducks give eggs, sheep give wool, cows give milk. A yellow bar shows hunger; red warns that an animal needs food. Products left on the ground expire after 45 seconds and blink near expiry.
5. Tap the well or its toolbar button to refill water. Refilling costs 20 coins, takes three playing seconds and fills to the current capacity. A full or busy well does not charge again.
6. Open **Market** or tap the barn/truck. Use plus/minus to choose products; optionally select animals. Review cargo capacity and send the truck. Selected cargo leaves immediately; coins arrive when the truck returns. Closing without dispatch leaves the farm unchanged.
7. Buy animals through **Animals**. Upgrade the well, warehouse or truck through **Upgrades**. Purchases and upgrades last for the current level.
8. Cats collect and carry products to the barn, reserving storage first. Dogs must reach a bear before holding it for eight seconds, followed by a 20-second rest. Helpers are not consumed by their work.
9. Tap a bear five times to cage it. Tap the finished cage once more to store it, requiring six warehouse spaces. A cage not collected within 20 seconds opens again. Each bear counts toward capture goals only once.
10. Complete all goals to earn a gold, silver or bronze medal and unlock the next level. Replaying can improve that level's medal and best time. Level timers do not impose automatic defeat.

The pause button and system Back pause gameplay. Backgrounding pauses and saves it. Returning to the app or continuing a saved run requires an explicit Resume. Market and shop panels pause all world timers while allowing their transactions. Help can be reopened at any time. Sound and haptics have separate controls in the menu and pause panel.

## Implemented content

- Twelve configured levels with collection, sales, earnings, ownership and bear-capture goals.
- Five domestic animal types, bears, three farm products and caged bears.
- Animal hunger, grass reservations, production, expiry, helper reservations, bear warnings, grace periods, cages and cooldowns.
- Warehouse volume, validated cargo drafts, delayed truck revenue and animal sales.
- Three tiers each for the well, warehouse and truck; unlock gates and animal limits.
- Level briefs, tutorials, pause/results, replay/next-level actions and local resume.
- English, Uzbek and Russian text under the `farmstead` translation namespace.
- Home route `/farmstead`, Profile medals/times, general completion history and Daily Challenge completion reporting.
- Six original illustrated animal sprite atlases with idle, eight-frame walking and feeding clips. The renderer follows travelled distance and horizontal direction; paused animals retain their current frame. Cage, hunger and carried-product indicators are drawn over the sprites. The same illustrations appear in the menu, animal shop and sale panel.
- Canvas-drawn scenery, growing grass, product pop/pickup flights, cage particles, water feedback, truck travel and animal departure effects. Movement rendering interpolates between simulation steps. Decorative motion respects the system's disable-animations setting.
- Original optional music/effects; the five WAV files total **219,340 bytes**. The six WebP animal atlases add **1,065,146 bytes** (640×640 each; 160×160 frames). No new package dependencies were added. GIF previews remain in documentation and are not bundled into the app.

## Source map

```text
lib/feature/farmstead/
  domain/
    farm_types.dart           entities and transient feedback events
    farm_balance.dart         prices, capacities, production and unlocks
    farm_levels.dart          the twelve level configurations
    farm_engine.dart          commands, goals, resources and simulation entry
    farm_economy.dart         well, upgrades, purchases and truck settlement
    farm_simulation.dart      producers, hunger, grass and bears
    farm_helpers.dart         cat reservations and dog protection
    farm_serialization.dart   complete run snapshots and validation
  data/
    farm_save_repository.dart versioned saves and previous valid backup
  game/
    farm_game.dart            Flame renderer, fixed-step clock and tap mapping
    farm_art.dart             product drawings and sprite/status composition
    farm_animal_motion.dart   idle/walk/eat selection, facing and visual clocks
    farm_animal_sprites.dart  shared decoded atlases and cached source rectangles
    farm_scenery.dart         original field, well, barn and truck
    farm_effects.dart         bounded transient visual effects
    farm_feedback.dart        owned audio players and optional haptics
  presentation/
    farm_cubit.dart           session orchestration and queued persistence
    farmstead_page.dart       route provider, lifecycle, portrait orientation
    farm_menu.dart            level selection, briefs and settings
    farm_hud.dart             resources, goals and compact toolbar
    farm_overlays.dart        tutorial, pause and result UI
    farm_sheets.dart          market, animal shop and upgrades
    farm_widgets.dart         clay controls and shared panels
    farm_strings.dart         localization and time formatting
    farm_postcard.dart        menu illustration from the actual game artwork
    farm_animal_portrait.dart shared artwork in shop and selling panels
    farm_profile_card.dart    saved medals and best times in Profile
test/farmstead/               engine, recovery and save regression tests
assets/audio/farmstead/       original synthesized music/effects
assets/images/farmstead/      six illustrated animal atlases and frame metadata
assets/icons/farmstead.svg    original Home icon
docs/previews/farmstead/      animated GIFs and an overview PNG (not bundled)
tool/farmstead/               exact art prompts and packaging script
```

The simulation is plain Dart; it has no Flutter, Flame, storage or wall-clock timers. `tick()` advances gameplay at 1/30-second steps, with the render accumulator capped after frame stalls. Rendering cannot change money or inventory. Commands and simulation steps update Cubit revisions; the UI refreshes at ten updates per second and immediately after actions. Canvas hit testing resolves bears, products and planting without Flame hitbox components.

The implementation uses one route-scoped Cubit and small engine library parts rather than two Cubits and many one-class folders from the proposed task tree. Manual, validated JSON avoids generated files for mutable simulation state. These choices keep ownership of the current run and write queue together. Pure domain files remain independent of persistence and rendering.

## Local storage

`FarmSaveRepository` uses the existing `StorageRepository` wrapper:

| Key | Content |
|---|---|
| `farmstead.save.v1` | Complete envelope: schema/content version, save date, settings, progress and active run |
| `farmstead.save.backup.v1` | Previous validated envelope |

An active run includes the level/run ID, RNG state, next entity ID, animals and their targets/cargo, field products, grass, inventory, counters, upgrades, all timers, the bear schedule and the frozen truck manifest. Restore pauses the run. No time elapsed while closed is simulated.

Writes are serialized, with immutable copies captured before enqueueing. Commands, backgrounding, transitions and five-second autosave intervals request persistence. Input is validated before either saved copy is changed. Malformed primary data falls back to the backup; a newer schema is preserved rather than overwritten. A failed write exposes Retry. This is local best-effort persistence, not a database transaction or cloud backup.

A completed run clears the active snapshot and stores medals/unlocks in the same envelope. An in-session run-ID guard prevents repeated completion handling. Existing generic history/Daily Challenge services are notified after a successful save; those separate shared-preference writes are not an atomic transaction with farm progress.

## Verification and remaining device checks

The user's standing instruction prohibits launching the app or simulator. Static analysis and source/configuration checks are performed; test sources are included for later execution. No runtime test pass, frame-rate measurement, device compatibility claim or twelve-level balance approval is implied.

The 2026-12-15 animal upgrade was checked with `dart --suppress-analytics analyze lib/feature/farmstead test/farmstead`. Asset checks verify all six sheets, alpha transparency, sixteen populated frames each, eight distinct walk frames, safe crop margins and eight-frame individual GIF previews. The game and simulator were not launched; test sources were analyzed but not executed. Earlier project/configuration checks covered localization keys/placeholders, source size limits, Xcode parsing and diff whitespace.

Before a store release, manually check touch alignment on small phones, large text, background/Back behavior, audio settings, process-kill resume with a truck away, all twelve levels' economy/medal times, and performance on an Android device. Tests can subsequently be run with `flutter test test/farmstead` by an authorized developer.

All farm assets are listed in [asset credits](../assets/CREDITS.md).
