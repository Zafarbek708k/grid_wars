"""Package the original generated PNG for Flutter and native launch screens."""

import hashlib
import json
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
BRIEF = Path(__file__).with_name('splash_hero_prompt.json')


def main():
    brief = json.loads(BRIEF.read_text())
    source = Image.open(brief['sourceFile']).convert('RGBA')
    # Only trim empty alpha and resize: no generated details are repainted.
    content = source.crop(source.getchannel('A').getbbox())
    outputs = [
        ('assets/images/splash_arena.webp', 960, 888),
        ('android/app/src/main/res/drawable-xxxhdpi/launch_emblem.webp', 576, 496),
        ('android/app/src/main/res/drawable-nodpi/splash_icon.webp', 768, 340),
        ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png', 160, 148),
        ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png', 320, 296),
        ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png', 480, 444),
    ]
    manifest = []
    for relative, canvas_size, content_size in outputs:
        scaled = content.copy()
        scaled.thumbnail((content_size, content_size), Image.Resampling.LANCZOS)
        canvas = Image.new('RGBA', (canvas_size, canvas_size), (0, 0, 0, 0))
        canvas.alpha_composite(scaled, ((canvas_size - scaled.width) // 2, (canvas_size - scaled.height) // 2))
        output = ROOT / relative
        output.parent.mkdir(parents=True, exist_ok=True)
        if output.suffix == '.webp':
            canvas.save(output, quality=84 if canvas_size == 960 else 80, method=6)
        else:
            canvas.save(output, optimize=True)
        data = output.read_bytes()
        manifest.append({'file': relative, 'size': [canvas_size, canvas_size], 'bytes': len(data),
                         'sha256': hashlib.sha256(data).hexdigest()})
    Path(__file__).with_name('manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    for entry in manifest:
        print(f"{entry['file']}: {entry['bytes']:,} bytes")


if __name__ == '__main__':
    main()
