#!/usr/bin/env python3
"""Slice Agent Sprite Forge painted hero sheets (4 dirs x 4x4) into
registered 128x192 v05 frames. Magenta key + despill, feet sole y=176,
centre x=64, consistent per-sheet scale from idle height."""
import os
import numpy as np
from PIL import Image

ROOT = os.path.expanduser("~/workspace/graphic-design-office")
SRC = os.path.join(ROOT, "game/assets/sprites/painted-fight-src")
OUT = os.path.join(ROOT, "game/assets/sprites")
# row-major cell index -> action name
ACTIONS = ["idle", "walk_1", "walk_2", "walk_3",
           "atk1_windup", "atk1_strike", "atk2_strike", "atk3_strike",
           "heavy_windup", "heavy_slam", "dodge", "hurt",
           "death_1", "death_2", "idle_2", "walk_4"]
SOLE, CX, TARGET_H, MAX_W = 176, 64, 158, 124


def key_magenta(im):
    a = np.asarray(im.convert("RGB")).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # magenta dominance distance
    dom = np.minimum(r, b) - g
    alpha = np.clip(255 - np.maximum(dom - 40, 0) * 4, 0, 255).astype(np.uint8)
    alpha[dom > 110] = 0
    out = np.dstack([a.astype(np.uint8), alpha])
    # despill: cap r/b at g+30 where semi-transparent
    semi = (alpha > 0) & (alpha < 255)
    for c in (0, 2):
        out[..., c] = np.where(semi, np.minimum(out[..., c], out[..., 1] + 30), out[..., c])
    return Image.fromarray(out, "RGBA")


def main():
    made = []
    for direction in ("down", "up", "left", "right"):
        sheet = key_magenta(Image.open(os.path.join(SRC, f"sheet-{direction}.webp")))
        cell = sheet.width // 4
        cells = [sheet.crop(((i % 4) * cell, (i // 4) * cell,
                             (i % 4 + 1) * cell, (i // 4 + 1) * cell)) for i in range(16)]
        idle_box = cells[0].getchannel("A").getbbox()
        scale = TARGET_H / (idle_box[3] - idle_box[1])
        for action, frame in zip(ACTIONS, cells):
            box = frame.getchannel("A").getbbox()
            if not box:
                raise SystemExit(f"empty cell {direction} {action}")
            crop = frame.crop(box)
            s = min(scale, MAX_W / crop.width, 170 / crop.height)
            w, h = max(1, round(crop.width * s)), max(1, round(crop.height * s))
            crop = crop.resize((w, h), Image.LANCZOS)
            canvas = Image.new("RGBA", (128, 192), (0, 0, 0, 0))
            canvas.alpha_composite(crop, (CX - w // 2, SOLE - h))
            name = f"btv_char_hero_{action}_{direction}_v05.png"
            canvas.save(os.path.join(OUT, name))
            made.append((name, w, h))
    for name, w, h in made:
        print(name, w, h)
    print("frames", len(made))


if __name__ == "__main__":
    main()
