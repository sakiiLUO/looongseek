"""Assemble a dsh-go pet pack from transparent pose PNGs.

Usage:
    python make_pet_pack.py <poses-dir> <out-dir> [--id looong] [--name 龙龙]

The poses directory must contain, each a transparent PNG of the same character:

    idle.png  happy.png  thinking.png  typing.png  sleeping.png  drag.png

Anything missing falls back to idle.png, so a partial set still builds. The
result is a schema-1 pack (`pack.json` + one flat gauge PNG per animation) loadable
straight into `app/assets/pets/<id>/`.
"""

import argparse
import json
import sys
from pathlib import Path

from PIL import Image

CANVAS = 96
MARGIN = 4
BASELINE = 92  # feet line; a few pixels below for a shadow

# pose file -> (animation name, frame count)
POSES = {
    "idle": ("idle", 2),
    "happy": ("happy", 1),
    "thinking": ("thinking", 1),
    "typing": ("typing", 1),
    "sleeping": ("sleeping", 1),
    "drag": ("drag", 1),
}

STATES = {
    "idle": ["idle"],
    "thinking": ["thinking"],
    "working": ["typing"],
    "juggling": ["typing"],
    "error": ["thinking"],
    "attention": ["happy"],
    "notification": ["happy"],
    "sweeping": ["typing"],
    "carrying": ["typing"],
    "sleeping": ["sleeping"],
    "waking": ["sleeping"],
    "roam": ["idle"],
}


def fit(src: Image.Image) -> Image.Image:
    """Trim to the character, scale into the canvas, feet on the baseline."""
    box = src.getbbox()
    if box:
        src = src.crop(box)
    limit = CANVAS - MARGIN * 2
    scale = min(limit / src.width, (BASELINE - MARGIN) / src.height)
    size = (max(1, round(src.width * scale)), max(1, round(src.height * scale)))
    scaled = src.resize(size, Image.LANCZOS)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    x = (CANVAS - size[0]) // 2
    y = BASELINE - size[1]
    canvas.alpha_composite(scaled, (x, max(MARGIN, y)))
    return canvas


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("poses")
    parser.add_argument("out")
    parser.add_argument("--id", default="looong")
    parser.add_argument("--name", default="looong")
    args = parser.parse_args()

    poses = Path(args.poses)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    idle = poses / "idle.png"
    if not idle.is_file():
        print(f"missing {idle}", file=sys.stderr)
        return 1
    fallback = Image.open(idle).convert("RGBA")

    animations = {}
    for pose, (animation, frames) in POSES.items():
        path = poses / f"{pose}.png"
        art = Image.open(path).convert("RGBA") if path.is_file() else fallback
        source = fit(art)
        if pose == "drag":
            # Carried: the body swings from the collar. Two frames either side
            # of upright read as dangling without drawing a hand.
            sheet = Image.new("RGBA", (CANVAS * 2, CANVAS), (0, 0, 0, 0))
            for index, degrees in enumerate((-9.0, 6.0)):
                frame = source.rotate(degrees, resample=Image.BICUBIC, center=(CANVAS / 2, 18))
                sheet.alpha_composite(frame, (CANVAS * index, 0))
            sheet.save(out / f"{animation}.png", optimize=True)
            sheet_cols, entry_frames = 2, [{"i": 0, "ms": 260}, {"i": 1, "ms": 260}]
        elif frames == 1:
            source.save(out / f"{animation}.png", optimize=True)
            sheet_cols, entry_frames = 1, [{"i": 0, "ms": 600}]
        else:
            # Two frames: the same art nudged up one pixel, a slow breath.
            sheet = Image.new("RGBA", (CANVAS * 2, CANVAS), (0, 0, 0, 0))
            sheet.alpha_composite(source, (0, 0))
            lifted = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
            lifted.alpha_composite(source.crop((0, 1, CANVAS, CANVAS)), (0, 0))
            sheet.alpha_composite(lifted, (CANVAS, 0))
            sheet.save(out / f"{animation}.png", optimize=True)
            sheet_cols, entry_frames = 2, [{"i": 0, "ms": 900}, {"i": 1, "ms": 900}]
        animations[animation] = {
            "sheet": f"{animation}.png",
            "frameW": CANVAS,
            "frameH": CANVAS,
            "cols": sheet_cols,
            "box": {"x": 0, "y": 0, "w": CANVAS, "h": CANVAS},
            "loop": True,
            "frames": entry_frames,
        }

    # Aliases: reaction names the app can ask for, drawn with the happy sheet.
    for alias in ("poke-left", "tickle"):
        animations[alias] = {
            "sheet": "happy.png",
            "frameW": CANVAS,
            "frameH": CANVAS,
            "cols": 1,
            "box": {"x": 0, "y": 0, "w": CANVAS, "h": CANVAS},
            "loop": False,
            "frames": [{"i": 0, "ms": 700}],
        }

    pack = {
        "schema": 1,
        "id": args.id,
        "name": args.name,
        "author": "looongseek",
        "license": "All rights reserved",
        "pixelArt": False,
        "scale": 1,
        "canvas": {"w": CANVAS, "h": CANVAS},
        "anchor": {"x": CANVAS / 2, "baseline": BASELINE},
        "contentBox": {"x": MARGIN, "y": MARGIN, "w": CANVAS - MARGIN * 2, "h": BASELINE - MARGIN},
        "animations": animations,
        "states": STATES,
        "reactions": {
            "tapLeft": ["happy", "poke-left"],
            "tapRight": ["happy", "poke-left"],
            "tickle": ["tickle", "happy"],
            "drag": "drag",
        },
    }
    (out / "pack.json").write_text(json.dumps(pack, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"pack -> {out} ({len(animations)} animations)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
