"""Build the activity indicator sprite sheets: a four-point sparkle, drawn flat.

Usage: python make_indicator.py <out assets/whale dir>

The indicator tints its sprite with one colour (BlendMode.srcIn), so the sheets
are white alpha shapes. A sparkle reads at 24px where a lightbulb silhouette only
reads as a blob. Four levels: still, wobble, spin, fast spin. Cells are 120x96,
six per row, as lib/ui/chat/widgets/whale_tail.dart expects.
"""

import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

CELL_W, CELL_H, COLS = 120, 96, 6
SS = 4  # supersampling for smooth edges


def sparkle(size: int, points: int = 4, inner: float = 0.30) -> Image.Image:
    big = size * SS
    img = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    cx = cy = big / 2
    outer = big * 0.46
    verts = []
    for i in range(points * 2):
        angle = -math.pi / 2 + i * math.pi / points
        radius = outer if i % 2 == 0 else outer * inner
        verts.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
    draw.polygon(verts, fill=(255, 255, 255, 255))
    return img.resize((size, size), Image.LANCZOS)


def place(art: Image.Image, scale: float, degrees: float) -> Image.Image:
    inner = max(1, round((min(CELL_W, CELL_H) - 16) * scale))
    resized = art.resize((inner, inner), Image.LANCZOS).rotate(degrees, resample=Image.BICUBIC, expand=True)
    cell = Image.new("RGBA", (CELL_W, CELL_H), (255, 255, 255, 0))
    cell.alpha_composite(resized, ((CELL_W - resized.width) // 2, (CELL_H - resized.height) // 2))
    return cell


def sheet(frames: int, fn) -> Image.Image:
    rows = max(1, math.ceil(frames / COLS))
    out = Image.new("RGBA", (CELL_W * COLS, CELL_H * rows), (255, 255, 255, 0))
    for i in range(frames):
        out.alpha_composite(fn(i, frames), ((i % COLS) * CELL_W, (i // COLS) * CELL_H))
    return out


def main() -> int:
    out_dir = Path(sys.argv[1])
    out_dir.mkdir(parents=True, exist_ok=True)
    art = sparkle(96)

    levels = [
        (1, 1, 0, lambda i, n: place(art, 0.72, 0)),
        (2, 24, 40, lambda i, n: place(art, 0.72 + 0.06 * math.sin(i / n * math.tau), 12 * math.sin(i / n * math.tau))),
        (3, 24, 35, lambda i, n: place(art, 0.72, 90 * i / n)),
        (4, 36, 22, lambda i, n: place(art, 0.72 + 0.04 * math.sin(i / n * math.tau), 180 * i / n)),
    ]
    manifest = {"frameWidth": CELL_W, "frameHeight": CELL_H, "columns": COLS, "levels": []}
    for level, frames, frame_ms, fn in levels:
        name = f"spark_{level}.png"
        sheet(frames, fn).save(out_dir / name, optimize=True)
        manifest["levels"].append(
            {"level": level, "image": name, "frames": frames, "frameMs": frame_ms, "source": "looong sparkle"}
        )
    (out_dir / "whale.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {len(levels)} levels into {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
