"""Pack original 4x4 animation sheets into small, aligned WebP atlases.

Usage: python build_animal_atlases.py --source-dir /path/to/animal-pngs
Sources must be named duck.png, sheep.png, cow.png, cat.png, dog.png, bear.png.
This only packages existing generated art; it does not call an image API.
"""

import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ANIMALS = ("duck", "sheep", "cow", "cat", "dog", "bear")
TILE = 160


def pack(source, destination):
    original = Image.open(source).convert("RGBA")
    cells, bounds = [], []
    for index in range(16):
        x, y = index % 4, index // 4
        box = tuple(round(value) for value in (
            x * original.width / 4, y * original.height / 4,
            (x + 1) * original.width / 4, (y + 1) * original.height / 4,
        ))
        cell = original.crop(box)
        bound = cell.getchannel("A").point(lambda a: 255 if a >= 64 else 0).getbbox()
        if bound is None:
            raise ValueError(f"Empty frame {index} in {source}")
        cells.append(cell)
        bounds.append(bound)

    max_width = max(b[2] - b[0] for b in bounds)
    max_height = max(b[3] - b[1] for b in bounds)
    scale = min((TILE - 16) / max_width, (TILE - 20) / max_height)
    atlas = Image.new("RGBA", (TILE * 4, TILE * 4))
    for index, (cell, bound) in enumerate(zip(cells, bounds)):
        left, top, right, bottom = bound
        # Preserve each animal's lateral motion; align ground contact, not heads.
        padding = 3
        crop = cell.crop((left - padding, top - padding, right + padding, bottom + padding))
        crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.Resampling.LANCZOS)
        x = round((TILE - cell.width * scale) / 2 + (left - padding) * scale)
        y = round(148 - (bottom - top + padding) * scale)
        frame = Image.new("RGBA", (TILE, TILE))
        frame.alpha_composite(crop, (x, y))
        atlas.alpha_composite(frame, (index % 4 * TILE, index // 4 * TILE))
    atlas.save(destination, "WEBP", quality=88, method=6, exact=True)
    return atlas


def frame(atlas, index):
    x, y = index % 4 * TILE, index // 4 * TILE
    return atlas.crop((x, y, x + TILE, y + TILE))


def font(size):
    for path in ["/System/Library/Fonts/Supplemental/Arial.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def preview(atlases, directory):
    directory.mkdir(parents=True, exist_ok=True)
    frames = []
    for clip, sequence in [("WALK", list(range(4, 12)) * 2), ("IDLE", list(range(4)) * 2), ("EAT", list(range(12, 16)) * 2)]:
        for index in sequence:
            image = Image.new("RGBA", (720, 590), "#edf3e4")
            draw = ImageDraw.Draw(image)
            draw.text((28, 18), "FARMSTEAD", font=font(27), fill="#28543e")
            draw.text((28, 54), f"Original animal animations / {clip}", font=font(17), fill="#69815c")
            for n, name in enumerate(ANIMALS):
                x, y = 18 + n % 3 * 234, 98 + n // 3 * 240
                draw.rounded_rectangle((x, y, x + 216, y + 224), radius=23, fill="#dae7c6")
                draw.ellipse((x + 43, y + 168, x + 173, y + 191), fill="#bfd09e")
                tile = frame(atlases[name], index)
                tile = tile.resize((190, 190), Image.Resampling.LANCZOS)
                image.alpha_composite(tile, (x + 13, y + 1))
                draw.text((x + 15, y + 196), name.upper(), font=font(16), fill="#2d513a")
            frames.append(image.convert("RGB"))
    palette = frames[0].quantize(colors=240)
    quantized = [im.quantize(palette=palette, dither=Image.Dither.FLOYDSTEINBERG) for im in frames]
    quantized[0].save(directory / "animals-preview.gif", save_all=True, append_images=quantized[1:], duration=125, loop=0, disposal=2)
    frames[0].save(directory / "animals-preview.png", optimize=True)
    for name, atlas in atlases.items():
        walk = []
        for index in range(4, 12):
            im = Image.new("RGBA", (TILE, TILE), "#edf3e4")
            im.alpha_composite(frame(atlas, index))
            walk.append(im.convert("RGB").quantize(colors=192))
        walk[0].save(directory / f"{name}-walk.gif", save_all=True, append_images=walk[1:], duration=125, loop=0, disposal=2)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, required=True)
    parser.add_argument("--output-dir", type=Path, default=Path("assets/images/farmstead"))
    parser.add_argument("--preview-dir", type=Path, default=Path("docs/previews/farmstead"))
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    atlases = {name: pack(args.source_dir / f"{name}.png", args.output_dir / f"{name}.webp") for name in ANIMALS}
    metadata = {
        "tileSize": TILE, "columns": 4, "rows": 4, "groundY": 148,
        "clips": {"idle": [0, 1, 2, 3], "walk": list(range(4, 12)), "eat": [12, 13, 14, 15]},
        "animals": {name: {"file": f"{name}.webp", "bytes": (args.output_dir / f"{name}.webp").stat().st_size} for name in ANIMALS},
    }
    (args.output_dir / "atlas.json").write_text(json.dumps(metadata, indent=2) + "\n")
    preview(atlases, args.preview_dir)
    print(json.dumps(metadata, indent=2))


if __name__ == "__main__":
    main()
