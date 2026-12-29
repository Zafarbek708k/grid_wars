# Asset credits

## Super Platformer characters

- `assets/images/platformer/hero.webp` and `turtle.webp` are original character sheets created for GridArena using OpenAI's built-in image generation tool. No third-party character art was used.
- `assets/images/platformer/crew.webp` contains the original Ember fox and Orbit robot. Each has idle, airborne, landing and running frames generated with the same tool.
- All three sheets are transparent WebP images with 16 frames arranged in a 4 × 4 grid. The hero has idle, running, jumping and landing poses. The tortoise has lookout, walking and shell retreat poses.
- `tool/platformer/character_prompts.json` records the original prompts and WebP packaging settings. Frame anchors are in `lib/feature/platformer/presentation/widgets/character_sprite.dart`.
- `docs/previews/platformer/{hero,turtle}.webp` are animated pose previews assembled from the same sheets. They are outside the Flutter asset bundle.

## GridArena splash illustration (2026-12-15)

- `assets/images/splash_arena.webp`: original 3D arcade sculpture generated with the built-in OpenAI image generation tool for this splash redesign. The controller, portal, chess piece, die and blocks are original illustrations; no downloaded game branding or characters are used.
- Exact prompt and original source location: `tool/splash/splash_hero_prompt.json`.
- `tool/splash/prepare_splash_art.py` preserves alpha and resizes the same illustration for Flutter, Android launch drawables and iOS `LaunchImage` scales. `tool/splash/manifest.json` records sizes and hashes.
- Wordmark, particles, perspective grid and entrance animation are rendered in Flutter; they are not baked into the image.

## GridArena game-library miniatures (2026-12-15)

- `assets/images/game_cards/*.webp`: sixteen original 3D-style game illustrations generated for GridArena with the built-in OpenAI image generation tool, then packaged as transparent WebP images. Each game has its own artwork; no stock game-controller icons are used in the Home cards.
- Exact prompts and original source records: `tool/game_art/game_art_prompts.json`. Packaging: `tool/game_art/prepare_game_art.py`.
- `assets/images/game_cards/manifest.json`: production file paths, sizes and checksums.
- `docs/previews/game_art/game-artwork-overview.png`: overview of those images; not bundled into Flutter.
- The platform-adventure artwork uses original floating platforms, coins and a star, without third-party characters or logos.

## Farmstead animal animation upgrade (2026-12-15)

- `assets/images/farmstead/{duck,sheep,cow,cat,dog,bear}.webp`: original animal illustrations generated for GridArena using the built-in OpenAI image generation tool. Each sheet contains four idle frames, eight walk frames and four feeding frames. No downloaded third-party animal artwork or Farm Frenzy assets are included.
- `assets/images/farmstead/atlas.json`: frame layout and packaged sizes.
- Exact prompts and original generated source locations: `tool/farmstead/animal_prompts.json`.
- Packaging and preview generation: `tool/farmstead/build_animal_atlases.py` (Pillow). Frames are aligned and resized from the generated artwork; original source PNGs remain unmodified in the generation output folder.
- `docs/previews/farmstead/*.gif` and `animals-preview.png`: previews of those same assets; excluded from the Flutter asset bundle.

## Farmstead (2026-10-30)

- `assets/icons/farmstead.svg`: original vector barn icon created for Game Hub.
- `lib/feature/farmstead/game/farm_art.dart` and `farm_scenery.dart`: original code-drawn animals, products, buildings and field, created for this project. No third-party artwork.
- `assets/audio/farmstead/{pop,reward,alert,error,meadow}.wav`: original synthesized tones and melody created for Game Hub; no recordings or third-party samples.
- No Farm Frenzy code, artwork, audio or branding is included. These original assets are project-owned and follow the project’s distribution terms.
