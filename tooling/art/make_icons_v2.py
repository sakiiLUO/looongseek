"""launcher icons v2: four palettes from one square logo, plus a mono glyph.

Usage: python make_icons_v2.py <logo.png> <res-dir>

- Every variant is the artwork itself, colour-graded: the logo is full-bleed, so
  an inset plate would show a hard square edge on the launcher.
- adaptive foreground = the same graded artwork on a transparent 108dp canvas
  (the existing per-variant gradient stays behind it, invisible).
- mono glyph: a flat four-point sparkle plus a dot (no portrait), for Android 13
  themed icons and the notification bar. Needs Pillow.
"""

import os
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
ADAPTIVE = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

VARIANTS = {
    "": "plain",
    "_night": "night",
    "_frost": "frost",
    "_ink": "ink",
}

FONT = os.environ.get("LOOONG_FONT") or ("C:/Windows/Fonts/msyhbd.ttc" if os.name == "nt" else "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc")


def recolor(art: Image.Image, mode: str) -> Image.Image:
    if mode == "plain":
        return art
    if mode == "night":
        darker = art.point(lambda v: int(v * 0.82))
        return Image.blend(darker, Image.new("RGBA", art.size, (26, 38, 78, 255)), 0.42)
    if mode == "frost":
        return Image.blend(art, Image.new("RGBA", art.size, (240, 246, 255, 255)), 0.38)
    # ink: deep navy ink, not grayscale — a tombstone grey reads as dead.
    base = art.convert("RGB")
    navy = Image.new("RGB", art.size, (22, 36, 64))
    inked = Image.blend(base, navy, 0.5)
    grey = inked.convert("L").convert("RGB")
    inked = Image.blend(inked, grey, 0.45)
    return Image.merge("RGBA", (*inked.split(), art.getchannel("A")))


def circular(img: Image.Image) -> Image.Image:
    size = img.width
    big = img.resize((size * 4, size * 4), Image.LANCZOS)
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, size * 4 - 1, size * 4 - 1), fill=255)
    out = Image.new("RGBA", (size * 4, size * 4), (0, 0, 0, 0))
    out.paste(big, (0, 0), mask)
    return out.resize((size, size), Image.LANCZOS)


def mono(size: int) -> Image.Image:
    """A flat white four-point sparkle plus a dot: the brand mark, readable at 24px."""
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    cx = cy = size / 2
    outer = size * 0.34
    inner = outer * 0.16
    draw.polygon(
        [
            (cx, cy - outer),
            (cx + inner, cy - inner),
            (cx + outer, cy),
            (cx + inner, cy + inner),
            (cx, cy + outer),
            (cx - inner, cy + inner),
            (cx - outer, cy),
            (cx - inner, cy - inner),
        ],
        fill=(255, 255, 255, 255),
    )
    dot = size * 0.075
    dx, dy = cx + outer * 0.72, cy - outer * 0.72
    draw.ellipse((dx - dot, dy - dot, dx + dot, dy + dot), fill=(255, 255, 255, 255))
    return canvas


def main() -> int:
    logo, res = Path(sys.argv[1]), Path(sys.argv[2])
    src = Image.open(logo).convert("RGBA")
    side = min(src.size)
    left, top = (src.width - side) // 2, (src.height - side) // 2
    art = src.crop((left, top, left + side, top + side))
    # The logo has rounded, transparent corners (~15% of the square). A launcher
    # that does not mask square icons would show them as holes, so fill them with
    # the artwork's own edge colour before grading.
    plate = Image.new("RGBA", art.size, (90, 143, 171, 255))
    plate.alpha_composite(art)
    art = plate

    written = 0
    for bucket, legacy_size in LEGACY.items():
        directory = res / f"mipmap-{bucket}"
        directory.mkdir(parents=True, exist_ok=True)
        fg_size = ADAPTIVE[bucket]
        for variant, mode in VARIANTS.items():
            painted = recolor(art, mode)
            painted.resize((legacy_size, legacy_size), Image.LANCZOS).save(
                directory / f"ic_launcher{variant}.png", optimize=True
            )
            circular(painted.resize((legacy_size, legacy_size), Image.LANCZOS)).save(
                directory / f"ic_launcher{variant}_round.png", optimize=True
            )
            painted.resize((fg_size, fg_size), Image.LANCZOS).save(
                directory / f"ic_launcher{variant}_foreground.png", optimize=True
            )
            written += 3

    nodpi = res / "drawable-nodpi"
    nodpi.mkdir(parents=True, exist_ok=True)
    mono(432).save(nodpi / "ic_launcher_mono.png", optimize=True)
    mono(96).save(nodpi / "ic_stat_logo.png", optimize=True)
    written += 2
    print(f"wrote {written} bitmaps into {res}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
