#!/usr/bin/env python3
"""Hand-painted-looking repaint for Beyond the Veil hero slice ONLY.

Slice: game/assets/sprites/btv_hero_*.png + btv_char_*.png
(body frames with baked weapons, armor overlays, helm overlays).

Geometry is provably preserved: dimensions and the alpha channel are copied
exactly, so silhouette, anchors, registration and facing cannot move.
Only the material layer is repainted, per the house recipe in
~/workspace/custom-skills/generative-painting/SKILL.md:
  layered translucent glazes (shadow / mid scumble / highlight),
  directional brush strokes following form + shadow hatching,
  thick-thin ink contour with seeded per-frame line boil,
  ember rim light on the lit side, ash grain + sparse pointillist dabs.
Deterministic: seed derives from the file basename, so re-runs reproduce.

Usage:
  python3 tools/handpainted_hero.py --contact before   # from backup dir
  python3 tools/handpainted_hero.py --contact after    # from sprites dir
  python3 tools/handpainted_hero.py --preview PATTERN  # repaint matches to /tmp
  python3 tools/handpainted_hero.py                    # repaint whole slice
"""
import argparse
import glob
import hashlib
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/hero")
SHOTS = os.path.join(ROOT, "shots-handpainted")
PATTERNS = ("btv_hero_*.png", "btv_char_*.png")

INK = np.array([26.0, 17.0, 24.0])        # deep warm near-black
SHADOW_TINT = np.array([38.0, 30.0, 58.0])  # violet-brown dusk shadow
CREAM = np.array([255.0, 214.0, 160.0])   # ember-lit highlight
EMBER = np.array([255.0, 158.0, 80.0])    # rim light
BOUNCE = np.array([64.0, 140.0, 130.0])   # teal-copper bounce


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:8], 16)


def value_noise(rng, h, w, cell):
    """Smooth irregular wash field in [0,1] (glaze bleed / boil)."""
    gh, gw = max(2, h // cell + 2), max(2, w // cell + 2)
    small = Image.fromarray((rng.random((gh, gw)) * 255).astype(np.uint8))
    big = small.resize((w, h), Image.BICUBIC)
    return np.asarray(big, dtype=np.float32) / 255.0


def erode(mask, iters):
    m = mask.copy()
    for _ in range(iters):
        m = (m & np.roll(m, 1, 0) & np.roll(m, -1, 0)
             & np.roll(m, 1, 1) & np.roll(m, -1, 1))
        m[0, :] = m[-1, :] = m[:, 0] = m[:, -1] = False
    return m


def blur(arr, radius):
    im = Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(radius)),
                      dtype=np.float32) / 255.0


def repair_separator_bars(rgb, alpha):
    """Recolour baked cream separator bars in armor/helm overlays.

    Pre-existing slice artifact: 2-6px near-white horizontal bands spanning
    the overlay (floating above the helm, across the chest on armor).
    Alpha is preserved exactly, so the band silhouette remains; its colour
    is repainted from the nearest material below/above in the same column,
    reading as a chest band / dark cap band instead of a white bar.
    Returns number of bar rows repaired.
    """
    lum = (0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1]
           + 0.114 * rgb[:, :, 2]) / 255.0
    m = alpha > 100
    h = alpha.shape[0]
    rowmean = np.array([lum[r, m[r]].mean() if m[r].sum() > 30 else 0.0
                        for r in range(h)])
    cand = (rowmean > 0.78) & (m.sum(axis=1) > 30)
    repaired = 0
    r = 0
    while r < h:
        if not cand[r]:
            r += 1
            continue
        start = r
        while r < h and cand[r]:
            r += 1
        # include dimmer fringe rows of the same bar
        while start > 0 and rowmean[start - 1] > 0.60 and m[start - 1].sum() > 30:
            start -= 1
        while r < h and rowmean[r] > 0.60 and m[r].sum() > 30:
            r += 1
        if r - start > 10:     # too tall to be a separator bar; leave it
            continue
        cand[start:r] = True
        for br in range(start, r):
            for x in np.where(m[br])[0]:
                src, dist = None, 0
                for d in range(1, 70):        # nearest material below
                    if br + d < h and not cand[br + d] and alpha[br + d, x] > 100:
                        src, dist = rgb[br + d, x], d
                        break
                if src is None:
                    for d in range(1, 70):    # else above
                        if br - d >= 0 and not cand[br - d] and alpha[br - d, x] > 100:
                            src, dist = rgb[br - d, x], d
                            break
                if src is not None:
                    # far source = floating helm band: sink it into the dusk;
                    # near source = chest band: keep material colour
                    rgb[br, x] = src * (0.45 if dist > 15 else 0.88)
            repaired += 1
    return repaired


def repaint(im, name):
    """Return repainted RGBA image; alpha copied exactly."""
    arr = np.asarray(im).astype(np.float32)
    rgb, alpha = arr[:, :, :3].copy(), arr[:, :, 3].copy()
    repair_separator_bars(rgb, alpha)
    h, w = alpha.shape
    s = h / 192.0  # 1.0 at 128x192, 0.5 / 0.25 for legacy frames
    rng = np.random.default_rng(seed_for(name))

    mask = alpha > 24
    band_w = max(1, round(2 * s))
    inner = erode(mask, band_w)          # interior (strokes live here)
    edge = mask & ~inner                 # contour band
    lum = (0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1]
           + 0.114 * rgb[:, :, 2]) / 255.0
    lum_b = blur(lum, max(0.6, 1.6 * s))

    # ---- layered glazes -------------------------------------------------
    q = np.round(rgb / 24.0) * 24.0                     # paint planes
    rgb = rgb * 0.62 + q * 0.38
    wash = value_noise(rng, h, w, max(4, int(26 * s)))  # irregular pooling
    rgb *= (0.90 + 0.20 * wash)[:, :, None]
    sh = np.clip((0.45 - lum_b) / 0.45, 0, 1) ** 1.3    # shadow glaze
    sh *= 0.65 + 0.35 * value_noise(rng, h, w, max(4, int(18 * s)))
    k = (0.20 * sh)[:, :, None]
    rgb = rgb * (1 - k) + SHADOW_TINT * k
    hi = np.clip((lum_b - 0.62) / 0.38, 0, 1)          # highlight glaze
    k = (0.13 * hi)[:, :, None]
    rgb = rgb * (1 - k) + CREAM * k
    grey = (0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1]
            + 0.114 * rgb[:, :, 2])[:, :, None]
    rgb = grey + (rgb - grey) * 1.08                    # slight saturation

    # ---- directional brush strokes --------------------------------------
    gy, gx = np.gradient(lum_b)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    pools = {
        "form": np.argwhere(inner & (alpha > 100)),
        "dark": np.argwhere(inner & (alpha > 100) & (lum_b < 0.40)),
        "bright": np.argwhere(inner & (alpha > 100) & (lum_b > 0.62)),
    }
    area = max(1, int(mask.sum()))
    n_strokes = int(area * 0.075 / max(s, 0.35) ** 0.5)
    for i in range(n_strokes):
        kind = ("dark" if i % 10 < 3 else
                "bright" if i % 10 == 9 else "form")
        pool = pools[kind] if len(pools[kind]) else pools["form"]
        if not len(pool):
            break
        y, x = pool[rng.integers(len(pool))]
        base = rgb[y, x]
        if kind == "dark":      # shadow hatching, fixed diagonal
            ang = 0.7 + rng.normal(0, 0.15)
            col = base * 0.62 + INK * 0.38
            length, width, a = rng.uniform(5, 10) * max(s, .3), max(1, round(1.6 * s)), rng.integers(30, 62)
        elif kind == "bright":  # dry-brush highlight
            ang = np.arctan2(-gx[y, x], gy[y, x]) + rng.normal(0, 0.3) \
                if abs(gx[y, x]) + abs(gy[y, x]) > 0.01 else -0.6
            col = base * 0.55 + CREAM * 0.45
            length, width, a = rng.uniform(4, 8) * max(s, .3), max(1, round(1.8 * s)), rng.integers(26, 54)
        else:                   # form stroke along iso-luminance contour
            if abs(gx[y, x]) + abs(gy[y, x]) > 0.01:
                ang = np.arctan2(-gx[y, x], gy[y, x])
            else:
                ang = -0.6
            ang += rng.normal(0, 0.32)
            dv = rng.choice([-28, -17, 15, 25])
            col = base + np.array([dv * 1.05, dv * 0.92, dv * 0.78])
            length, width, a = rng.uniform(6, 14) * max(s, .3), max(1, round(2.4 * s)), rng.integers(26, 58)
        dx, dy = np.cos(ang) * length / 2, np.sin(ang) * length / 2
        c = tuple(int(np.clip(v, 0, 255)) for v in col) + (int(a),)
        draw.line([x - dx, y - dy, x + dx, y + dy], fill=c, width=int(width))
    ov = np.asarray(overlay).astype(np.float32)
    oa = (ov[:, :, 3:4] / 255.0) * inner[:, :, None]   # never cross contour
    rgb = rgb * (1 - oa) + ov[:, :, :3] * oa

    # ---- ink contour (seeded line boil) + inner detail ink --------------
    boil = value_noise(rng, h, w, max(3, int(9 * s)))
    strength = np.clip(0.88 - lum_b * 0.55, 0.28, 0.88) * (0.5 + 0.6 * boil)
    strength = np.where(lum_b > 0.75, strength * 0.35, strength)  # broken in light
    ink_col = rgb * 0.25 + INK * 0.75
    k = (strength * edge)[:, :, None]
    rgb = rgb * (1 - k) + ink_col * k
    grad = np.hypot(gx, gy)
    detail = inner & (grad > 0.16)
    k = (0.30 * np.clip((grad - 0.16) / 0.25, 0, 1)
         * (0.55 + 0.45 * boil) * detail)[:, :, None]
    rgb = rgb * (1 - k) + ink_col * k

    # ---- rim / bounce light ---------------------------------------------
    mblur = blur(mask.astype(np.float32), max(0.8, 2.0 * s))
    ny, nx = np.gradient(mblur)  # points inward; negate for outward normal
    rim = np.clip((-ny) * 1.6 + nx * -0.9, 0, 1)  # lit from upper-right
    k = (0.42 * rim * edge * (1 - 0.5 * hi))[:, :, None]
    rgb = rgb * (1 - k) + EMBER * k
    bounce = np.clip(ny * 1.8 + nx * 0.7, 0, 1)   # lower-left bounce
    k = (0.16 * bounce * edge)[:, :, None]
    rgb = rgb * (1 - k) + BOUNCE * k

    # ---- ash grain + sparse pointillist dabs ----------------------------
    grain = rng.normal(0, 5.5, (h, w)).astype(np.float32)
    rgb += grain[:, :, None] * mask[:, :, None]
    speck = rng.random((h, w))
    rgb += np.where(mask & (speck < 0.012), 20.0, 0.0)[:, :, None]
    rgb -= np.where(mask & (speck > 0.988), 20.0, 0.0)[:, :, None]
    dabs = mask & (lum_b > 0.68) & (rng.random((h, w)) < 0.02)
    k = (0.5 * dabs)[:, :, None]
    rgb = rgb * (1 - k) + EMBER * k

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    out[:, :, 3] = alpha.astype(np.uint8)          # alpha EXACT
    out[alpha == 0, :3] = 0
    return Image.fromarray(out, "RGBA")


def slice_files(directory):
    files = []
    for pat in PATTERNS:
        files += glob.glob(os.path.join(directory, pat))
    return sorted(files)


# Representative tiles: (label, [layers bottom->top]) composited on dusk ground.
SETS = ["ash_smith", "desert", "frost", "marsh", "void", "archive"]
TILES = (
    [(f"idle {d}", [f"btv_char_hero_idle_{d}_v05.png"])
     for d in ("down", "up", "left", "right")]
    + [("walk1 down", ["btv_char_hero_walk_1_down_v05.png"]),
       ("walk2 right", ["btv_char_hero_walk_2_right_v05.png"]),
       ("atk windup", ["btv_char_hero_atk1_windup_right_v05.png"]),
       ("atk strike", ["btv_char_hero_atk1_strike_right_v05.png"]),
       ("heavy slam", ["btv_char_hero_heavy_slam_down_v05.png"]),
       ("dodge", ["btv_char_hero_dodge_down_v05.png"]),
       ("hurt", ["btv_char_hero_hurt_down_v05.png"]),
       ("death2", ["btv_char_hero_death_2_down_v05.png"])]
    + [(f"set {s}", ["btv_char_hero_idle_down_v05.png",
                      f"btv_hero_armor_{s}_idle_down_v04.png",
                      f"btv_hero_helm_{s}_idle_down_v04.png"]) for s in SETS]
    + [("armor only", ["btv_hero_armor_ash_smith_idle_down_v04.png"]),
       ("helm only", ["btv_hero_helm_ash_smith_idle_down_v04.png"]),
       ("idle v04", ["btv_char_hero_idle_down_v04.png"]),
       ("idle v02", ["btv_char_hero_idle_down_v02.png"]),
       ("idle v01", ["btv_char_hero_idle_down_v01.png"]),
       ("sheet v01", ["btv_char_hero_sheet_v01.png"])]
    + [(f"walk{d} down", [f"btv_char_hero_walk_{d}_down_v05.png"])
       for d in (1, 2, 3, 4)]
    + [("atk2", ["btv_char_hero_atk2_strike_down_v05.png"]),
       ("atk3", ["btv_char_hero_atk3_strike_left_v05.png"]),
       ("chop", ["btv_char_hero_chop_1_v04.png"]),
       ("mine", ["btv_char_hero_mine_1_v04.png"]),
       ("armor atk", ["btv_char_hero_atk1_strike_down_v05.png",
                      "btv_hero_armor_void_atk1_strike_down_v04.png",
                      "btv_hero_helm_void_atk1_strike_down_v04.png"]),
       ("armor walk", ["btv_char_hero_walk_2_down_v05.png",
                       "btv_hero_armor_frost_walk_2_down_v04.png",
                       "btv_hero_helm_frost_walk_2_down_v04.png"]),
       ("death1 right", ["btv_char_hero_death_1_right_v05.png"]),
       ("idle2 down", ["btv_char_hero_idle_2_down_v05.png"])
       if os.path.exists(os.path.join(SPRITES, "btv_char_hero_idle_2_down_v05.png"))
       else ("attack v04", ["btv_char_hero_attack_down_v04.png"])]
)


def contact_sheet(which):
    src = BACKUP if which == "before" else SPRITES
    cols, tw, th, label_h = 12, 128, 192, 16
    rows = (len(TILES) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tw, rows * (th + label_h)), (42, 34, 48))
    draw = ImageDraw.Draw(sheet)
    for i, (label, layers) in enumerate(TILES):
        x, y = (i % cols) * tw, (i // cols) * (th + label_h)
        # subtle ground ellipse so rim/occlusion reads against dusk
        draw.ellipse([x + 18, y + th - 34, x + tw - 18, y + th - 8],
                     fill=(58, 46, 58))
        for layer in layers:
            path = os.path.join(src, layer)
            if not os.path.exists(path):
                print("MISSING", layer)
                continue
            im = Image.open(path).convert("RGBA")
            if im.size != (tw, th):
                im = im.resize((tw, th), Image.NEAREST)
            sheet.paste(im, (x, y), im)
        draw.text((x + 4, y + th + 2), label, fill=(220, 205, 190))
    os.makedirs(SHOTS, exist_ok=True)
    out = os.path.join(SHOTS, f"hero-{which}.jpg")
    sheet.save(out, quality=88)
    print(out, sheet.size, os.path.getsize(out), "bytes,", len(TILES), "tiles")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--contact", choices=("before", "after"))
    ap.add_argument("--preview", metavar="PATTERN",
                    help="repaint backup matches into /tmp/hero-preview")
    args = ap.parse_args()

    if args.contact:
        contact_sheet(args.contact)
        return
    if args.preview:
        outdir = "/tmp/hero-preview"
        os.makedirs(outdir, exist_ok=True)
        for path in sorted(glob.glob(os.path.join(BACKUP, args.preview))):
            im = Image.open(path).convert("RGBA")
            repaint(im, os.path.basename(path)).save(
                os.path.join(outdir, os.path.basename(path)))
            print("preview", os.path.basename(path))
        return

    files = slice_files(SPRITES)
    backups = slice_files(BACKUP)
    if len(files) != len(backups):
        sys.exit(f"ABORT: {len(files)} sprites vs {len(backups)} backups")
    for path in files:  # always repaint from pristine backup (idempotent)
        name = os.path.basename(path)
        im = Image.open(os.path.join(BACKUP, name)).convert("RGBA")
        out = repaint(im, name)
        assert out.size == im.size
        assert np.array_equal(np.asarray(out)[:, :, 3],
                              np.asarray(im)[:, :, 3]), name
        out.save(path, optimize=True)
    print(f"repainted {len(files)} frames")


if __name__ == "__main__":
    main()
