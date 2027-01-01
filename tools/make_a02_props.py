#!/usr/bin/env python3
"""A02 props: painterly 4x repaint of region props that only had 32px v01.

Runtime truth: _sprite() swaps btv_prop_*_v01.png -> _v04.png if it exists
(scale *= 0.25, LINEAR filter). Props below had no v04, so they rendered
as 32px pixel art scaled 2-3x NEAREST next to painted hero/valley props.
Creating a 4x _v04 file routes automatically, same footprint, no code edit.
Original v01 files are untouched (they are the backup / fallback).

Method (procedural, NOT hand-painted): silhouette-preserving repaint.
Upscale 4x LANCZOS, then per-pixel: dusk material grade (lift shadows to
cold plum, warm copper mids, soften daylight highlights), painterly
value-noise tooth modulated by luminance, warm rim light on the alpha
edge (dusk key light), cool bounce on lower edge, vertical grounding
gradient, soft contact shadow at base inside canvas. Shape/identity and
hue family of each prop are preserved; flat pixel read is removed.
.import files are left for Godot --import to generate.
Local only, no push/commit/APK. Sheet: shots-a02/props-sheet.png
"""
import hashlib
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-a02")

# Region props with v01 only (verified: no _v04 on disk before A02).
PROPS = [
 # forest / marsh
 "darkwood_tree", "ash_tree", "poison_herb", "reed_clump", "copper_bell",
 "brazier_light", "fishing_pool", "salted_copper_node",
 # desert / heights
 "desert_palm", "old_well", "shade_pillar", "salt_deposit", "sandglass_node",
 "iron_node", "iron_node_rich", "frost_iron_node", "frost_pine",
 "ice_crystal", "forge_vent", "iron_construct",
 # ruins / throne / waste
 "archive_pillar", "cold_seat", "throne", "veil_crack", "seal_circle",
 "lightning_rod", "storm_ore_node", "void_node", "tree_eternal_ash",
 "root_heart", "ash_pile",
 # shrines used in every region
 "flame_shrine", "blue_flame_brazier",
 # special ground decals routed via v04 swap (z=0 / prop path)
]
TILES_V04 = ["cracked_circle"]  # btv_tile_cracked_circle_v01 -> _v04


def noise_field(rng, w, h, cells):
    grid = np.array([[rng.random() for _ in range(cells + 1)]
                     for _ in range(cells + 1)], dtype=np.float64)
    img = Image.fromarray((grid * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.array(img).astype(np.float64) / 255.0


def repaint(src_path, seed):
    src = Image.open(src_path).convert("RGBA")
    w, h = src.size[0] * 4, src.size[1] * 4
    big = src.resize((w, h), Image.LANCZOS)
    # soften pixel steps in alpha, keep silhouette
    a = np.array(big.getchannel("A")).astype(np.float64)
    a_img = Image.fromarray(a.astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
    a = np.array(a_img).astype(np.float64)
    rgb = np.array(big.convert("RGB")).astype(np.float64)
    lum = rgb @ np.array([0.2126, 0.7152, 0.0722])
    rng = random.Random(seed)
    tooth = (noise_field(rng, w, h, 6) * 0.55 + noise_field(rng, w, h, 14) * 0.30
             + noise_field(rng, w, h, 30) * 0.15)
    # painterly value tooth, stronger in mids
    mid = 1.0 - np.abs(lum / 255.0 - 0.5) * 1.2
    rgb *= (1.0 + (tooth - 0.5) * 0.34 * np.clip(mid, 0.25, 1.0))[..., None]
    # dusk grade: cold plum shadows, copper-warm mids, tamed highlights
    t = np.clip(lum / 255.0, 0, 1)
    shadow = np.array([34, 30, 46], dtype=np.float64)
    warm = np.array([150, 92, 52], dtype=np.float64)
    rgb = rgb * 0.88 + shadow * (np.clip(0.45 - t, 0, None) * 0.55)[..., None]
    rgb = rgb * (1 - 0.10 * np.clip(1 - np.abs(t - 0.5) * 2, 0, 1)[..., None]) \
        + warm * (0.10 * np.clip(1 - np.abs(t - 0.5) * 2, 0, 1))[..., None]
    hi = np.clip(t - 0.78, 0, None) * 0.35
    rgb = rgb * (1 - hi[..., None]) + np.array([236, 224, 200]) * hi[..., None]
    # grounding: darker toward base
    grad = np.linspace(1.04, 0.82, h)[:, None]
    rgb *= grad[..., None]
    # rim light: alpha edge band, warm from upper side, cool below
    edge = a - np.array(Image.fromarray(a.astype(np.uint8))
                        .filter(ImageFilter.MinFilter(5))).astype(np.float64)
    edge = np.clip(edge / 255.0, 0, 1)
    upper = np.linspace(1.0, 0.25, h)[:, None]
    rgb += np.array([255, 170, 90]) * (edge * upper * 0.38)[..., None]
    rgb += np.array([90, 110, 160]) * (edge * (1 - upper) * 0.16)[..., None]
    out = np.dstack([np.clip(rgb, 0, 255), a]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    # soft contact shadow at base, behind sprite, inside canvas
    shadow_img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(shadow_img)
    d.ellipse([w * 0.14, h * 0.90, w * 0.86, h * 0.995], fill=(8, 6, 12, 110))
    shadow_img = shadow_img.filter(ImageFilter.GaussianBlur(max(2, w // 32)))
    return Image.alpha_composite(shadow_img, img)


def main():
    os.makedirs(SHOTS, exist_ok=True)
    jobs = [(f"btv_prop_{p}", p) for p in PROPS] + [(f"btv_tile_{t}", t) for t in TILES_V04]
    done = []
    for base, _ in jobs:
        src = os.path.join(SPRITES, base + "_v01.png")
        dst = os.path.join(SPRITES, base + "_v04.png")
        if not os.path.exists(src):
            print("MISSING src", base); continue
        if os.path.exists(dst):
            print("exists, skipped (not A02 to overwrite):", base + "_v04"); continue
        seed = int(hashlib.md5(base.encode()).hexdigest()[:8], 16)
        img = repaint(src, seed)
        img.save(dst)
        done.append(base)
        print("wrote", base + "_v04.png", img.size)
    # contact sheet before/after at game-ish scale (team-only)
    cell_w, cell_h = 150, 190
    cols = 6
    rows = (len(jobs) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cell_w, rows * cell_h), (24, 22, 28))
    d = ImageDraw.Draw(sheet)
    for i, (base, label) in enumerate(jobs):
        x, y = (i % cols) * cell_w, (i // cols) * cell_h
        for j, suf in enumerate(["_v01.png", "_v04.png"]):
            p = os.path.join(SPRITES, base + suf)
            if not os.path.exists(p):
                continue
            im = Image.open(p).convert("RGBA")
            im.thumbnail((cell_w // 2 - 6, cell_h - 34), Image.NEAREST if j == 0 else Image.LANCZOS)
            sheet.paste(im, (x + 4 + j * (cell_w // 2), y + 22), im)
        d.text((x + 4, y + 5), label[:24], fill=(240, 220, 180))
    sheet.save(os.path.join(SHOTS, "props-sheet.png"))
    print("sheet", sheet.size, "done", len(done))


if __name__ == "__main__":
    main()
