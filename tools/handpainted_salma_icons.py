#!/usr/bin/env python3
"""Salma — hand-painted-looking repaint of Beyond the Veil icons/items/UI/decals.

Slice ONLY: game/assets/sprites/btv_icon_*.png, btv_item_*.png,
btv_ui_*.png, btv_decal_*.png

Method (generative-painting skill, dark-fantasy gouache): geometry is provably
unchanged (same dimensions, alpha channel restored byte-for-byte, RGB restored
where alpha==0); only the material layer is repainted — mild posterize into
paint bands, irregular translucent glaze (multi-octave noise + dusk light
falloff), directional brush strokes drawn along form contours (perpendicular
to the luminance gradient) in colours sampled from the sprite itself,
pointillist ember dabs on bright warm pixels (large sprites only), internal
ink from luminance edges, broken warm near-black edge ink, copper-ember rim
on the top-left light side, fine ash grain. Scale-aware: 32px icons get a
gentle glaze/grain/1px edge ink so they stay readable at display size;
128px+ get full strokes/contour/rim. Decal stays soft (no hard edge ink);
UI panel gets the charcoal/stone treatment.

Repaint source is always the backup, so re-running iterates from the
original and never compounds. Deterministic per-file seed.
"""
import glob
import hashlib
import math
import os
import random
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/salma")
SHOTS = os.path.join(ROOT, "shots-handpainted")
PATTERNS = ("btv_icon_*.png", "btv_item_*.png", "btv_ui_*.png", "btv_decal_*.png")
INK = np.array([26.0, 18.0, 16.0])       # warm near-black, never pure #000
EMBER = np.array([255.0, 166.0, 88.0])   # copper-ember rim


def slice_files():
    out = set()
    for p in PATTERNS:
        out.update(glob.glob(os.path.join(SPRITES, p)))
    return sorted(out)


def ensure_backup(files):
    os.makedirs(BACKUP, exist_ok=True)
    made = 0
    for f in files:
        dst = os.path.join(BACKUP, os.path.basename(f))
        if not os.path.exists(dst):          # never overwrite originals
            shutil.copy2(f, dst)
            made += 1
    return made


def params(name, w, h):
    s = max(w, h)
    if "btv_decal_" in name:
        return dict(kind="decal", bits=6, glaze=0.07, strokes=260, slen=(6, 16),
                    swidth=2, salpha=(14, 34), grain=0.06, edge=0.0, ewidth=1,
                    internal=0.18, rim=0.0, dabs=90, sat=1.05, con=1.02, sharp=1.0)
    if s <= 32:      # tiny icons: gentle, readability first
        return dict(kind="tiny", bits=6, glaze=0.055, strokes=110, slen=(3, 7),
                    swidth=1, salpha=(20, 42), grain=0.032, edge=0.42, ewidth=1,
                    internal=0.22, rim=0.22, dabs=0, sat=1.06, con=1.04, sharp=1.15)
    if s <= 64:
        return dict(kind="mid", bits=5, glaze=0.08, strokes=320, slen=(4, 11),
                    swidth=2, salpha=(22, 50), grain=0.05, edge=0.55, ewidth=2,
                    internal=0.35, rim=0.32, dabs=25, sat=1.06, con=1.04, sharp=1.05)
    if s <= 128:     # full treatment
        return dict(kind="large", bits=5, glaze=0.12, strokes=950, slen=(7, 22),
                    swidth=3, salpha=(26, 64), grain=0.055, edge=0.65, ewidth=2,
                    internal=0.45, rim=0.40, dabs=70, sat=1.07, con=1.05, sharp=1.0)
    return dict(kind="panel", bits=5, glaze=0.10, strokes=1700, slen=(10, 28),
                swidth=4, salpha=(22, 54), grain=0.07, edge=0.55, ewidth=3,
                internal=0.50, rim=0.30, dabs=40, sat=1.05, con=1.05, sharp=1.0)


def noise_field(rng, w, h, cell):
    gw, gh = max(2, w // cell + 2), max(2, h // cell + 2)
    small = Image.fromarray((rng.random((gh, gw)) * 255).astype(np.uint8))
    return np.asarray(small.resize((w, h), Image.BICUBIC), dtype=np.float64) / 255.0


def erode(mask_img, width):
    m = mask_img
    for _ in range(width):
        m = m.filter(ImageFilter.MinFilter(3))
    return m


def repaint(src_path):
    name = os.path.basename(src_path)
    orig = Image.open(src_path).convert("RGBA")
    w, h = orig.size
    P = params(name, w, h)
    seed = int(hashlib.md5(name.encode()).hexdigest()[:8], 16)
    rng = np.random.default_rng(seed)
    rnd = random.Random(seed)
    alpha = orig.getchannel("A")
    a = np.asarray(alpha, dtype=np.float64) / 255.0

    rgb_img = ImageOps.posterize(orig.convert("RGB"), P["bits"])
    rgb = np.asarray(rgb_img, dtype=np.float64)

    # --- layered glaze: irregular noise octaves + dusk light from top-left
    n1 = noise_field(rng, w, h, max(6, w // 8))
    n2 = noise_field(rng, w, h, max(3, w // 20))
    yy, xx = np.mgrid[0:h, 0:w]
    light = 1.0 - (xx + yy) / max(1.0, (w + h - 2))
    glaze = 1.0 + P["glaze"] * ((n1 - 0.5) * 1.4 + (n2 - 0.5) * 0.7) \
        + 0.07 * (light - 0.5)
    rgb *= glaze[..., None]
    # warm-cool split glaze: lit side warms, shadow side cools slightly
    rgb[..., 0] *= 1.0 + 0.03 * (light - 0.5)
    rgb[..., 2] *= 1.0 - 0.03 * (light - 0.5)
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB").convert("RGBA")

    # --- brush strokes along form (perpendicular to luminance gradient)
    lum = np.asarray(orig.convert("L"), dtype=np.float64)
    gy, gx = np.gradient(lum)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    solid = np.argwhere(a > 0.75)
    if len(solid) == 0:
        solid = np.argwhere(a > 0.15)
    base_rgb = np.asarray(base.convert("RGB"), dtype=np.float64)
    fallback = rnd.uniform(-0.6, -0.25)
    for _ in range(P["strokes"]):
        y, x = solid[rnd.randrange(len(solid))]
        g = math.hypot(gx[y, x], gy[y, x])
        ang = (math.atan2(gy[y, x], gx[y, x]) + math.pi / 2) if g > 6 else fallback
        ang += rnd.gauss(0, 0.22)
        ln = rnd.uniform(*P["slen"])
        dx, dy = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2
        col = base_rgb[y, x] * rnd.uniform(0.78, 1.28)
        col = np.clip(col + rnd.uniform(-8, 14), 0, 255)
        dr.line([x - dx, y - dy, x + dx, y + dy],
                fill=(int(col[0]), int(col[1]), int(col[2]),
                      rnd.randint(*P["salpha"])),
                width=max(1, P["swidth"] - (1 if rnd.random() < 0.4 else 0)))
    # clip strokes to eroded silhouette so nothing spills past the form
    clip = erode(alpha.point(lambda v: 255 if v > 40 else 0),
                 1 if P["kind"] != "tiny" else 0)
    overlay.putalpha(Image.composite(overlay.getchannel("A"),
                                     Image.new("L", (w, h), 0), clip))
    base.alpha_composite(overlay)

    # --- pointillist ember dabs on bright warm pixels (large only)
    if P["dabs"]:
        warm = np.argwhere((a > 0.8) & (base_rgb[..., 0] > 150)
                           & (base_rgb[..., 0] > base_rgb[..., 2] + 40))
        if len(warm):
            dab = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            dd = ImageDraw.Draw(dab)
            for _ in range(P["dabs"]):
                y, x = warm[rnd.randrange(len(warm))]
                r = rnd.uniform(0.8, 2.2 if P["kind"] != "panel" else 3.0)
                c = EMBER * rnd.uniform(0.75, 1.05)
                dd.ellipse([x - r, y - r, x + r, y + r],
                           fill=(int(min(255, c[0])), int(c[1]), int(c[2]),
                                 rnd.randint(50, 110)))
            dab.putalpha(Image.composite(dab.getchannel("A"),
                                         Image.new("L", (w, h), 0), clip))
            base.alpha_composite(dab)

    rgb = np.asarray(base.convert("RGB"), dtype=np.float64)

    # --- internal ink from luminance edges
    edges = orig.convert("L").filter(ImageFilter.FIND_EDGES).filter(
        ImageFilter.GaussianBlur(0.7))
    e = np.asarray(edges, dtype=np.float64) / 255.0
    e = np.clip((e - 0.10) / 0.55, 0, 1) * (a > 0.05)
    rgb *= (1.0 - P["internal"] * e[..., None] * 0.75)

    # --- broken edge ink + copper rim on the light (top-left) side
    if P["edge"] > 0:
        solid_mask = alpha.point(lambda v: 255 if v > 128 else 0)
        inner = erode(solid_mask, P["ewidth"])
        band = (np.asarray(solid_mask, dtype=np.float64)
                - np.asarray(inner, dtype=np.float64)) / 255.0
        # semi-transparent fringe pixels also take ink
        band = np.maximum(band, ((a > 0.03) & (a <= 0.5)).astype(np.float64) * 0.8)
        broken = 0.55 + 0.45 * noise_field(rng, w, h, 4)
        # rim mask: edge pixels whose up/left neighbour is transparent
        ap = np.pad(a > 0.5, 1)
        rim_mask = band * ((~ap[:-2, 1:-1]) | (~ap[1:-1, :-2]))
        ink_amt = P["edge"] * band * broken * (1.0 - 0.65 * rim_mask)
        rgb = rgb * (1 - ink_amt[..., None]) + INK * ink_amt[..., None]
        rim_amt = P["rim"] * rim_mask * broken
        rgb = rgb * (1 - rim_amt[..., None]) + EMBER * rim_amt[..., None]

    # --- ash grain + sparse speckle
    grain = rng.normal(0, P["grain"], (h, w))
    speck = (rng.random((h, w)) < 0.012) * rng.choice([-1, 1], (h, w)) * 0.16
    rgb *= (1.0 + grain + speck)[..., None]

    out = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB")
    out = ImageEnhance.Color(out).enhance(P["sat"])
    out = ImageEnhance.Contrast(out).enhance(P["con"])
    if P["sharp"] != 1.0:
        out = ImageEnhance.Sharpness(out).enhance(P["sharp"])

    # --- restore geometry exactly: original alpha, original RGB where clear
    out = out.convert("RGBA")
    out.putalpha(alpha)
    arr = np.asarray(out).copy()
    oarr = np.asarray(orig)
    arr[a == 0] = oarr[a == 0]
    return Image.fromarray(arr, "RGBA"), P["kind"]


def contact_sheet(paths, dst):
    cols, cell = 20, 96
    rows = math.ceil(len(paths) / cols)
    sheet = Image.new("RGB", (cols * cell, rows * cell), (26, 21, 18))  # dusk ash
    for i, p in enumerate(paths):
        im = Image.open(p).convert("RGBA")
        if max(im.size) <= 32:
            im = im.resize((64, 64), Image.NEAREST)   # judge pixels honestly
        else:
            im.thumbnail((cell - 8, cell - 8), Image.LANCZOS)
        x = (i % cols) * cell + (cell - im.width) // 2
        y = (i // cols) * cell + (cell - im.height) // 2
        sheet.paste(im, (x, y), im)
    os.makedirs(SHOTS, exist_ok=True)
    sheet.save(dst, quality=88)
    return sheet.size


def main():
    files = slice_files()
    made = ensure_backup(files)
    backups = [os.path.join(BACKUP, os.path.basename(f)) for f in files]
    print(f"slice={len(files)} backup_new={made} backup_total="
          f"{len(glob.glob(os.path.join(BACKUP, '*.png')))}")
    print("before sheet:", contact_sheet(
        backups, os.path.join(SHOTS, "salma-before.jpg")))

    kinds, diffs = {}, []
    for f, b in zip(files, backups):
        out, kind = repaint(b)          # always from original backup
        kinds[kind] = kinds.get(kind, 0) + 1
        o = Image.open(b).convert("RGBA")
        assert out.size == o.size, f
        assert out.getchannel("A").tobytes() == o.getchannel("A").tobytes(), f
        diffs.append(np.abs(np.asarray(out, dtype=np.int16)
                            - np.asarray(o, dtype=np.int16))[..., :3].mean())
        out.save(f, optimize=True)
    print("after sheet:", contact_sheet(
        files, os.path.join(SHOTS, "salma-after.jpg")))
    print(f"repainted={len(files)} kinds={kinds} "
          f"mean_abs_rgb_diff={np.mean(diffs):.2f} "
          f"min={np.min(diffs):.2f} max={np.max(diffs):.2f}")


if __name__ == "__main__":
    sys.exit(main())
