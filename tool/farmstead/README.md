# Farmstead animal artwork

The production artwork was created with the built-in image generation tool, using the exact per-animal prompts in `animal_prompts.json`. The source PNG locations are a local provenance record, not runtime dependencies. The app loads only the six committed WebP files under `assets/images/farmstead/`.

Each source is a transparent **4×4 atlas**:

- Frames 0–3: idle / breathing / blink.
- Frames 4–11: eight-step walk loop.
- Frames 12–15: feeding loop (currently used by producing animals).

Prepare a directory containing `duck.png`, `sheep.png`, `cow.png`, `cat.png`, `dog.png`, `bear.png`, then package using Python with Pillow:

```sh
python3 tool/farmstead/build_animal_atlases.py --source-dir /path/to/original-atlases
```

The script leaves originals untouched, aligns ground contact, retains relative lateral motion, adds safe transparent margins and writes 640×640 WebP sheets. Each frame is 160×160. It also creates GIF previews in `docs/previews/farmstead/`; documentation is excluded from Flutter's asset list.

`FarmAnimalMotion` is visual state separate from the saved simulation. Its clips derive from actual movement and eating state. Walk phase advances with distance, facing follows horizontal movement, and pause freezes clocks. Different entity IDs offset the initial visual phase. `FarmAnimalSprites` loads and decodes each sheet once and shares it between the Flame renderer and Flutter portraits. No Lottie package or independent GIF player is required.

After regenerating artwork, review all sixteen frames per species, the walk-loop transition, feeding poses, transparency on a colored background and safe margins. Validate credits and packaged size. The GIFs are art previews, not a recording or performance test of the app.
