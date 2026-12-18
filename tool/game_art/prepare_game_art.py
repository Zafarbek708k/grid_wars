"""Package generated game miniatures into small transparent library images.

Only repacks existing artwork; does not call an API or alter the originals.
Usage: python prepare_game_art.py --sources game_art_prompts.json
"""

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

GAMES = {
    "farmstead": ("Farmstead", "#43846c"),
    "mario2D": ("Super Platformer", "#f8973d"),
    "ticTacToe": ("Tic Tac Toe", "#4285ef"),
    "fifteenPuzzle": ("15 Puzzle", "#2fafa3"),
    "chess": ("Chess", "#ad8567"),
    "sudoku": ("Sudoku", "#7975ce"),
    "math": ("Mental", "#45b88a"),
    "nard": ("Nard", "#db626e"),
    "wordSearch": ("Word Search", "#d966a6"),
    "game2048": ("2048", "#d8a73f"),
    "minesweeper": ("Minesweeper", "#89ab57"),
    "oceanSweep": ("Ocean Sweep", "#4ebac5"),
    "snake": ("Snake", "#9971db"),
    "hangman": ("Hangman", "#c9a45f"),
    "tetris": ("Tetris", "#d7bb4e"),
    "bubbleShooter": ("Bubble Shooter", "#67b7e1"),
}


def font(size, bold=False):
    local = Path("assets/fonts/exo") / ("Exo-Bold.ttf" if bold else "Exo-Regular.ttf")
    if local.exists():
        return ImageFont.truetype(str(local), size)
    return ImageFont.load_default()


def prepare(source, destination):
    image = Image.open(source).convert("RGBA")
    alpha = image.getchannel("A")
    bounds = alpha.point(lambda a: 255 if a > 24 else 0).getbbox()
    if bounds is None or alpha.getextrema()[0] != 0:
        raise ValueError(f"Missing subject or alpha transparency: {source}")
    # Crop only empty padding; keep the entire subject and its contact shadow.
    x0, y0, x1, y1 = bounds
    margin = max(6, round(max(image.size) * 0.015))
    image = image.crop((max(0, x0 - margin), max(0, y0 - margin), min(image.width, x1 + margin), min(image.height, y1 + margin)))
    image.thumbnail((292, 292), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (320, 320))
    canvas.alpha_composite(image, ((320 - image.width) // 2, (320 - image.height) // 2))
    canvas.save(destination, "WEBP", quality=87, method=6, exact=True)
    return canvas


def overview(images, destination):
    width, height = 960, 1130
    canvas = Image.new("RGBA", (width, height), "#101c2b")
    draw = ImageDraw.Draw(canvas)
    draw.text((35, 22), "GridArena", font=font(34, True), fill="#f6f1e8")
    draw.text((36, 68), "Original 3D game artwork", font=font(18), fill="#96acbd")
    for index, (key, (label, accent)) in enumerate(GAMES.items()):
        x, y = 24 + index % 4 * 234, 113 + index // 4 * 247
        draw.rounded_rectangle((x, y, x + 214, y + 228), radius=25, fill="#1d3044", outline=accent, width=2)
        image = images[key].resize((190, 190), Image.Resampling.LANCZOS)
        canvas.alpha_composite(image, (x + 12, y + 3))
        box = draw.textbbox((0, 0), label, font=font(16, True))
        draw.text((x + (214 - box[2]) / 2, y + 196), label, font=font(16, True), fill="#ffffff")
    destination.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(destination, optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources", required=True, type=Path)
    parser.add_argument("--output", type=Path, default=Path("assets/images/game_cards"))
    parser.add_argument("--preview", type=Path, default=Path("docs/previews/game_art/game-artwork-overview.png"))
    args = parser.parse_args()
    source_data = json.loads(args.sources.read_text())
    paths = source_data["sourceFiles"]
    if set(paths) != set(GAMES):
        raise ValueError("Expected exactly the sixteen game sources")
    args.output.mkdir(parents=True, exist_ok=True)
    images, manifest = {}, {"size": 320, "format": "webp", "games": {}}
    for key, (label, _) in GAMES.items():
        file = args.output / f"{key}.webp"
        images[key] = prepare(Path(paths[key]), file)
        manifest["games"][key] = {
            "label": label, "file": file.name, "bytes": file.stat().st_size,
            "sha256": hashlib.sha256(file.read_bytes()).hexdigest(),
        }
    manifest["totalBytes"] = sum(item["bytes"] for item in manifest["games"].values())
    (args.output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    overview(images, args.preview)
    print(f"Packaged {len(images)} unique images; {manifest['totalBytes']} bytes total")
    print(f"Preview: {args.preview}")


if __name__ == "__main__":
    main()
