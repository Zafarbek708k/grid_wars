# GridArena splash artwork and launch screen

The original 3D controller-and-portal sculpture was generated with the **built-in image_gen tool**, not the API/CLI fallback. The full prompt and source PNG location are in `splash_hero_prompt.json`. The original PNG is preserved; the app reads only the packaged project assets.

- Flutter hero: `assets/images/splash_arena.webp`, 960×960 with alpha, 130,010 bytes.
- Native Android: density-aware launch emblem plus a padded Android 12+ system splash icon, 79,780 bytes combined. Light and dark launch themes use the same navy background.
- Native iOS: matching transparent `LaunchImage` at 1×, 2× and 3×, rendered at 160 points against the navy launch storyboard.
- `manifest.json` records all six files, dimensions, byte sizes and checksums. The source PNG is not bundled.

With Pillow installed, regenerate exports using:

```sh
python3 tool/splash/prepare_splash_art.py
```

The source path is provenance for this machine. Another machine needs that PNG, or a new generation and an updated source path. Packaging only trims empty alpha, resizes and encodes the image; it does not repaint the generated illustration.

## Flutter presentation

`Splash` retains the existing 2.6-second introductory interval, uses a cancellable navigation timer and fades into the library. A single finite animation controller drives the hero entrance, gently drifting particles and staged wordmark reveal. `SplashAtmosphere`, `SplashHero`, `SplashBrand` and `SplashFooter` keep the code separated and every Dart file below 350 lines. Reduced-motion mode shows the composition without movement. Small screens scale the composition down rather than clipping it.

Copy is localized in English, Uzbek and Russian. The displayed game count comes from active `HomeScreenApps` entries. Resolving `AppConfigBloc` uses its existing constructor initialization; the splash no longer adds a duplicate initialization event.

The bottom dock was reduced from a 90px body (84px face + 6px rim) to **63px** (59px face + 4px rim), exactly 70% at normal text size. Labels, emblems and padding are compacted together. Text enlargement can grow the dock for accessibility, and the OS gesture-safe area is retained.

Validation: static Dart analysis, translation parity, XML parsing, asset alpha/dimension/safe-margin checks and diff whitespace checks. The illustration was visually inspected. No app, emulator, simulator, runtime test, or platform build was launched; native rendering and startup timing remain device checks for the owner.
