# GridArena game library artwork

All sixteen Home games have their own original 3D miniature. The images were created using the built-in image generation tool, with a shared material, camera and lighting brief. They are not downloaded stock icons. The exact per-game prompts and generated source locations are recorded in `game_art_prompts.json`.

The sixteen production WebP images total **392,258 bytes** (about 383 KiB). Each is 320×320 with alpha transparency. Preview artwork and the original generation PNGs are excluded from Flutter's asset bundle.

## Pack the images

The source metadata maps every enum identifier to its generated PNG. With Pillow installed:

```sh
python3 tool/game_art/prepare_game_art.py --sources tool/game_art/game_art_prompts.json
```

Packaging preserves the original PNGs, removes empty padding, keeps alpha transparency, fits the miniature within safe margins and exports a 320×320 WebP. The production files are in `assets/images/game_cards/`. `manifest.json` records names, sizes and hashes. The overview in `docs/previews/game_art/` is an artwork contact sheet, not a screenshot or a device performance test.

The local source paths are provenance only. Another machine needs copies of those originals or regenerated art, then an updated `sourceFiles` mapping. The app itself uses only the packaged WebP images.

## App integration

- `HomeScreenApps.artwork` exhaustively maps all sixteen games to their own asset path. Existing SVG symbols remain available to unrelated interface elements.
- `GameArtwork` contains the image widget and density-aware decode sizes, capped at the source's 320px dimensions.
- `PlayCard` puts the artwork above the game name and existing rating, with a shaded accent surface.
- `InActiveGameCard` uses the same illustration, dimmed, with its coming-soon label.
- The library remains three columns wide. A slightly taller card gives the miniatures room.
- Games with `isActive == false` appear only in the coming-soon group; they no longer also appear in Play Now.

Check transparency on a dark background, all sixteen unique paths, recognizable subjects at small sizes, safe crop margins, label wrapping and the inactive card. Static analysis and asset checks do not establish runtime FPS or device compatibility. The app and simulator are not launched by the agent.

Validation on 2026-12-15: `dart --suppress-analytics analyze lib test` reported no issues. Asset checks confirmed sixteen unique hashes, the exhaustive enum mapping, alpha transparency, safe crop margins, packaged sizes and the three-column library layout in source. The full overview was visually inspected. No app, simulator, or runtime tests were launched.
