#!/usr/bin/env python3
"""Painted cobblestone path tile (screenshot cycle: flat beige path rectangles).
128px, derived from ash v05 ground darkened warm + shaded cobble stones,
drawn wrapped so it tiles seamlessly. Original procedural art."""
import random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

SRC = "game/assets/sprites/btv_tile_ash_ground_a_v05.png"
OUT = "game/assets/sprites/btv_mx_tile_path_v04.png"
S = 128
rng = random.Random(42)

base = Image.open(SRC).convert("RGB").resize((S, S))
base = ImageEnhance.Brightness(base).enhance(0.55)
base = ImageEnhance.Color(base).enhance(0.55)
# warm the mortar
warm = Image.new("RGB", (S, S), (62, 50, 40))
img = Image.blend(base, warm, 0.45)
d = ImageDraw.Draw(img, "RGBA")

def stone(cx, cy, w, h, tone):
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            x, y = cx + ox, cy + oy
            d.ellipse([x - w/2, y - h/2 + 3, x + w/2, y + h/2 + 3], fill=(28, 22, 18, 255))
            d.ellipse([x - w/2, y - h/2, x + w/2, y + h/2], fill=tone + (255,))
            d.ellipse([x - w/2 + 4, y - h/2 + 3, x + w/2 - 10, y + 2],
                      fill=tuple(min(255, c + 34) for c in tone) + (160,))
            for _ in range(14):
                px = x + rng.uniform(-w/2 + 4, w/2 - 4)
                py = y + rng.uniform(-h/2 + 3, h/2 - 3)
                c = rng.randint(-22, 22)
                d.point((px, py), fill=tuple(max(0, min(255, t + c)) for t in tone) + (255,))

rows = [(11, 0), (32, 16), (53, 0), (75, 16), (96, 0), (117, 16)]
for cy, off in rows:
    for cx in range(off - 16, S + 16, 32):
        tone = (rng.randint(76, 98), rng.randint(66, 84), rng.randint(54, 70))
        stone(cx + rng.randint(-3, 3), cy + rng.randint(-2, 2),
              rng.randint(26, 31), rng.randint(17, 21), tone)
for _ in range(260):  # grit in the mortar
    x, y = rng.randrange(S), rng.randrange(S)
    c = rng.randint(60, 150)
    d.point((x, y), fill=(c, int(c * 0.82), int(c * 0.62), 255))
img = img.filter(ImageFilter.GaussianBlur(0.6))
img.save(OUT)
print("wrote", OUT, img.size)
