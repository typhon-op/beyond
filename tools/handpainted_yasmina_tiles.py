#!/usr/bin/env python3
"""Yasmina — hand-painted-looking repaint of btv_tile_*.png (Beyond the Veil).

Own PIL/numpy tool (no upstream scripts). Geometry is provably preserved:
same path, exact dimensions, exact alpha bytes, same mode. Only the material
layer changes: layered translucent glazes, directional brush marks, ash grain,
value separation, Jinn dusk palette (ash / black sand / basalt / copper /
ember), with each family's identity hue kept (ice stays cold, poison stays
green, lava stays ember...).

Tileability: every added field is periodic (integer-frequency sinusoids and
wrap-interpolated value noise), brush dabs/speckles are drawn wrapped at all
9 offsets, no vignette, no contour. Opaque ground tiles whose original edges
mismatch get a partial offset-feather harmonisation so they still tile.

Idempotent: originals are backed up first (never overwritten); repaints always
read from the backup when it exists, so iterating never double-paints.
"""
import argparse
import hashlib
import math
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw

BASE = os.path.expanduser("~/workspace/graphic-design-office")
SPRITES = os.path.join(BASE, "game/assets/sprites")
BACKUP = os.path.join(BASE, "backups/pre-handpainted-20270101/yasmina")
SHOTS = os.path.join(BASE, "shots-handpainted")

# Jinn dusk palette (linear-ish 0..1 sRGB values)
BASALT = np.array([0.075, 0.065, 0.095])      # violet-black shadow glaze
BLACK_SAND = np.array([0.13, 0.11, 0.10])
ASH = np.array([0.62, 0.58, 0.53])
WARM_ASH = np.array([0.87, 0.73, 0.55])       # dry-brush highlight
COPPER = np.array([0.58, 0.34, 0.19])
EMBER = np.array([1.00, 0.46, 0.16])
TEAL_COPPER = np.array([0.16, 0.42, 0.40])
PALE_FROST = np.array([0.82, 0.89, 0.94])
PALE_TEAL = np.array([0.62, 0.85, 0.82])
VIOLET = np.array([0.34, 0.24, 0.52])


def family(name):
    """Return (kind, direction, desat, shadow, highlight, mid_glaze, accent)."""
    n = name
    if "detail_" in n or "cracked_circle" in n or "lava_crack" in n:
        return ("detail", "diag", 0.15, BASALT, WARM_ASH, COPPER, EMBER)
    if any(k in n for k in ("lava", "ember_rock", "scorched", "forge", "foundry")):
        return ("ember", "diag", 0.12, BASALT, EMBER, COPPER, EMBER)
    if any(k in n for k in ("ice", "frost", "snow")):
        return ("frost", "diag", 0.14, np.array([0.10, 0.12, 0.20]), PALE_FROST,
                np.array([0.45, 0.58, 0.70]), PALE_FROST)
    if "poison" in n:
        return ("poison", "horiz", 0.22, np.array([0.05, 0.10, 0.05]),
                np.array([0.72, 0.92, 0.55]), np.array([0.25, 0.50, 0.22]),
                np.array([0.65, 0.95, 0.40]))
    if any(k in n for k in ("water", "mirage", "oasis", "drowned", "marsh_water")):
        return ("water", "horiz", 0.20, np.array([0.04, 0.09, 0.12]), PALE_TEAL,
                TEAL_COPPER, PALE_TEAL)
    if "shade_pool" in n or "void" in n:
        return ("void", "diag", 0.25, BASALT, np.array([0.72, 0.64, 0.92]),
                VIOLET, np.array([0.75, 0.65, 1.00]))
    if any(k in n for k in ("forest", "reed", "web")):
        return ("forest", "vert", 0.28, np.array([0.05, 0.09, 0.07]),
                np.array([0.70, 0.78, 0.58]), TEAL_COPPER, WARM_ASH)
    if any(k in n for k in ("sand", "quicksand", "copper_salt")):
        return ("sand", "diag", 0.14, np.array([0.16, 0.11, 0.08]), WARM_ASH,
                COPPER, EMBER)
    if "bridge_plank" in n:
        return ("wood", "horiz", 0.22, np.array([0.10, 0.07, 0.05]), WARM_ASH,
                COPPER, COPPER)
    if "lair" in n:
        # confetti-bright lair floors get the strongest dusk glaze
        return ("lair", "diag", 0.45, BASALT, WARM_ASH, COPPER, EMBER)
    if any(k in n for k in ("ash", "waste", "hub_wash")):
        return ("ash", "diag", 0.18, BASALT, WARM_ASH, COPPER, EMBER)
    # stone / rock / floor / ruin / cave / mud / generic ground
    return ("stone", "diag", 0.22, BASALT, WARM_ASH, COPPER, EMBER)


def periodic_noise(rng, h, w, gy, gx):
    """Value noise on a gy x gx lattice, bilinear with wrap => tileable."""
    grid = rng.random((gy, gx)).astype(np.float32)
    ys = np.linspace(0, gy, h, endpoint=False)
    xs = np.linspace(0, gx, w, endpoint=False)
    y0 = np.floor(ys).astype(int); x0 = np.floor(xs).astype(int)
    fy = (ys - y0)[:, None]; fx = (xs - x0)[None, :]
    # smoothstep interpolation weights (still periodic)
    fy = fy * fy * (3 - 2 * fy); fx = fx * fx * (3 - 2 * fx)
    y0m, x0m = y0 % gy, x0 % gx
    y1m, x1m = (y0 + 1) % gy, (x0 + 1) % gx
    top = grid[np.ix_(y0m, x0m)] * (1 - fx) + grid[np.ix_(y0m, x1m)] * fx
    bot = grid[np.ix_(y1m, x0m)] * (1 - fx) + grid[np.ix_(y1m, x1m)] * fx
    return (top * (1 - fy) + bot * fy).astype(np.float32)


def glaze_field(rng, h, w):
    """Layered translucent glaze mottling: 4 periodic octaves, ~0..1."""
    f = (0.42 * periodic_noise(rng, h, w, 3, 3)
         + 0.28 * periodic_noise(rng, h, w, 6, 6)
         + 0.19 * periodic_noise(rng, h, w, 12, 12)
         + 0.11 * periodic_noise(rng, h, w, 24, 24))
    return f / max(f.max(), 1e-6)


def brush_field(rng, h, w, direction, low):
    """Directional brush streaks: integer-frequency sinusoid warped by the
    low-frequency glaze field => periodic, hand-laid, never a perfect grid."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    s = max(h, w) / 128.0
    if direction == "horiz":      # strokes run horizontally
        kx, ky = 2, int(round(26 * s)) or 8
    elif direction == "vert":     # strokes run vertically
        kx, ky = int(round(26 * s)) or 8, 2
    else:                         # diagonal hatching
        k = int(round(17 * s)) or 6
        kx, ky = k, k
    phase = 2 * math.pi * (kx * xx / w + ky * yy / h) + 5.0 * (low - 0.5)
    streak = 0.5 + 0.5 * np.sin(phase)
    # second, counter-leaning pass at lower weight (cross-hatch in shadow)
    phase2 = 2 * math.pi * ((kx // 2 + 1) * xx / w - (ky // 2 + 1) * yy / h) \
        + 4.0 * (low - 0.5) + rng.random() * 6.28
    streak2 = 0.5 + 0.5 * np.sin(phase2)
    return (0.72 * streak + 0.28 * streak2).astype(np.float32)


def toroidal_blur_lum(lum, radius):
    """Gaussian blur with wrap (tile 3x3, blur, crop centre)."""
    img = Image.fromarray((np.clip(lum, 0, 1) * 255).astype(np.uint8))
    big = Image.new("L", (img.width * 3, img.height * 3))
    for dy in range(3):
        for dx in range(3):
            big.paste(img, (dx * img.width, dy * img.height))
    from PIL import ImageFilter
    big = big.filter(ImageFilter.GaussianBlur(radius))
    c = big.crop((img.width, img.height, img.width * 2, img.height * 2))
    return np.asarray(c).astype(np.float32) / 255.0


def harmonise_edges(rgb, strength):
    """Partial offset-feather: move the original edge seam to the centre and
    feather it there; the new edges are original interior pixels, so the tile
    wraps. strength 0..1 blends this with the untouched base."""
    h, w = rgb.shape[:2]
    rolled = np.roll(rgb, (h // 2, w // 2), axis=(0, 1))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    # distance to centre cross, feather band 22% of size
    dx = np.abs(xx - w / 2) / (0.22 * w)
    dy = np.abs(yy - h / 2) / (0.22 * h)
    mask = np.clip(1 - np.minimum(dx, dy), 0, 1)
    mask = mask * mask * (3 - 2 * mask)
    # feathered version: near centre cross, mix rolled with its mirror-offset
    # counterpart (the other side of the original seam)
    counter = np.roll(rolled, (h // 2, w // 2), axis=(0, 1))  # == original
    feathered = rolled * (1 - 0.5 * mask[..., None]) \
        + counter * (0.5 * mask[..., None])
    back = np.roll(feathered, (-(h // 2), -(w // 2)), axis=(0, 1))
    return rgb * (1 - strength) + back * strength


def edge_mismatch(rgb):
    dx = np.abs(rgb[:, 0] - rgb[:, -1]).mean()
    dy = np.abs(rgb[0, :] - rgb[-1, :]).mean()
    return float((dx + dy) / 2)


def repaint(name, im):
    kind, direction, desat, shadow, highlight, mid, accent = family(name)
    seed = int(hashlib.sha256(name.encode()).hexdigest()[:8], 16)
    rng = np.random.default_rng(seed)
    w, h = im.size
    alpha = None
    if im.mode == "RGBA":
        alpha = np.asarray(im)[:, :, 3].copy()
    rgb = np.asarray(im.convert("RGB")).astype(np.float32) / 255.0
    orig_rgb = rgb.copy()
    opaque = alpha is None or alpha.min() >= 250
    centred_motif = kind == "detail" or "hub_wash" in name or "lava_pool" in name

    # 0) legacy small tiles with a dark frame border => checker seams when
    # tiled; crop the 1px frame and stretch the interior back to size
    if opaque and w <= 32 and kind not in ("detail", "ember"):
        lum0 = rgb.mean(axis=2)
        border = np.concatenate([lum0[0], lum0[-1], lum0[:, 0], lum0[:, -1]]).mean()
        if lum0[2:-2, 2:-2].mean() - border > 0.04:
            inner = Image.fromarray(
                (np.clip(rgb[1:-1, 1:-1], 0, 1) * 255).astype(np.uint8))
            rgb = np.asarray(inner.resize((w, h), Image.BILINEAR),
                             dtype=np.float32) / 255.0

    # 1) tileability of the base itself (opaque grounds with bad seams only)
    if opaque and not centred_motif:
        em = edge_mismatch(rgb)
        if em > 0.035:
            strength = min(0.85, (em - 0.035) / 0.09)
            rgb = harmonise_edges(rgb, strength)

    if "lair_floor" in name:
        # soften confetti shapes / sub-tile grid into a painted floor wash;
        # brush + grain layers below restore the hand-laid surface
        soft = np.stack([toroidal_blur_lum(rgb[..., c], max(2.0, w / 32.0))
                         for c in range(3)], axis=-1)
        rgb = rgb * 0.25 + soft * 0.75
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1]
           + 0.114 * rgb[..., 2]).astype(np.float32)

    # 2) value separation: gentle S-curve + toroidal local contrast
    lum2 = lum + 0.38 * (lum * lum * (3 - 2 * lum) - lum)
    detail = lum - toroidal_blur_lum(lum, max(1.2, w / 64.0))
    gain = 0.15 if ('lair_floor' in name or lum.mean() > 0.8) else 0.60 if kind == 'detail' else 0.45
    lum2 = np.clip(lum2 + gain * detail, 0, 1)
    scale = np.where(lum > 0.02, lum2 / np.maximum(lum, 0.02), 1.0)
    rgb = np.clip(rgb * np.clip(scale, 0.55, 1.9)[..., None], 0, 1)
    lum = lum2

    # 3) dusk desaturation toward luminance (identity hue kept, glare removed)
    rgb = rgb * (1 - desat) + lum[..., None] * desat

    # 4) layered glazes, modulated by periodic mottling
    glaze = glaze_field(rng, h, w)
    glaze2 = glaze_field(rng, h, w)
    shadow_w = ((1 - lum) ** 2) * (0.20 + 0.24 * glaze)
    rgb = rgb * (1 - shadow_w[..., None]) + shadow * shadow_w[..., None]
    mid_w = np.sin(math.pi * np.clip(lum, 0, 1)) * (0.035 + 0.10 * glaze2)
    rgb = rgb * (1 - mid_w[..., None]) + mid * mid_w[..., None]
    hi_w = (lum ** 3) * (0.09 + 0.15 * glaze)
    rgb = rgb * (1 - hi_w[..., None]) + highlight * hi_w[..., None]
    # broad warm/cool dusk wash (perpetual dusk: warm light, cool shadow)
    wash = 0.10 + 0.12 * glaze2
    rgb[..., 0] = np.clip(rgb[..., 0] * (1 + 0.06 * wash), 0, 1)
    rgb[..., 2] = np.clip(rgb[..., 2] * (1 - 0.06 * wash)
                          + 0.03 * (1 - lum) * wash, 0, 1)

    if lum.std() < 0.07:  # near-flat original: glaze must carry the surface
        rgb = np.clip(rgb * (0.86 + 0.28 * glaze[..., None])
                      * (0.92 + 0.16 * glaze2[..., None]), 0, 1)

    # 5) directional brush marks: dry-brush on lights, hatching in shadow
    brush = brush_field(rng, h, w, direction, glaze)
    dry = np.clip((brush - 0.62) / 0.38, 0, 1) * np.clip(lum - 0.25, 0, 1)
    rgb = rgb * (1 - 0.17 * dry[..., None]) \
        + highlight * (0.17 * dry[..., None])
    hatch = np.clip((0.38 - brush) / 0.38, 0, 1) * np.clip(0.75 - lum, 0, 1)
    rgb = rgb * (1 - 0.20 * hatch[..., None]) \
        + shadow * (0.20 * hatch[..., None])
    rgb = np.clip(rgb * (0.965 + 0.07 * brush[..., None]), 0, 1)

    # 6) ash grain (fine periodic tooth) — no blur-as-style
    grain = periodic_noise(rng, h, w, max(8, h // 2), max(8, w // 2))
    grain2 = rng.random((h, w)).astype(np.float32)  # per-pixel tooth;
    # make it wrap-safe by mirroring the last row/col onto the first
    grain2[0, :] = grain2[-1, :]; grain2[:, 0] = grain2[:, -1]
    rgb = np.clip(rgb * (0.92 + 0.16 * grain[..., None])
                  + (grain2[..., None] - 0.5) * 0.045 * (1 - 0.55 * lum[..., None]), 0, 1)

    out = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), "RGB")

    # 7) tactile dabs + pointillist accents, drawn wrapped (9 offsets)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    area_scale = (w * h) / (128 * 128)
    n_dabs = int(175 * area_scale) if kind != "detail" else int(110 * area_scale)
    n_dabs = max(50, n_dabs)
    base_ang = {"horiz": 0.0, "vert": math.pi / 2, "diag": math.pi / 4}[direction]
    dab_cols = [shadow, highlight, mid, ASH, BLACK_SAND]
    dab_wts = [0.30, 0.24, 0.13, 0.21, 0.12]
    for _ in range(n_dabs):
        cx, cy = rng.random() * w, rng.random() * h
        ang = base_ang + rng.normal(0, 0.35)
        length = w * (0.10 + 0.26 * rng.random() ** 2)
        wid = max(1.0, w / 128.0 * (1.2 + 2.4 * rng.random()))
        col = dab_cols[rng.choice(len(dab_cols), p=dab_wts)]
        a = int((9 + 26 * rng.random()) * (1.9 if kind == 'detail' else 1.0))
        rgba = tuple(int(c * 255) for c in col) + (a,)
        dx, dy = math.cos(ang) * length / 2, math.sin(ang) * length / 2
        for oy in (-h, 0, h):
            for ox in (-w, 0, w):
                d.line([cx - dx + ox, cy - dy + oy, cx + dx + ox, cy + dy + oy],
                       fill=rgba, width=int(round(wid)))
    # sparse ember / mote accents (punctuation, ~one surface in four)
    if kind in ("ember", "ash", "sand", "lair", "stone", "detail", "water",
                "void", "frost", "poison"):
        base_acc = 14 if kind in ("ember", "ash", "sand", "lair", "stone") else 7
        if kind == "detail" or "hub_wash" in name:
            base_acc = 3
        n_acc = max(2, min(56, int(base_acc * area_scale)))
        if w <= 32 and kind not in ("detail", "ember"):
            n_acc = 0
        for _ in range(n_acc):
            cx, cy = rng.random() * w, rng.random() * h
            r = max(0.6, w / 128.0 * (0.55 + 1.05 * rng.random()))
            a = int(42 + 82 * rng.random())
            rgba = tuple(int(c * 255) for c in accent) + (a,)
            for oy in (-h, 0, h):
                for ox in (-w, 0, w):
                    d.ellipse([cx - r + ox, cy - r + oy, cx + r + ox, cy + r + oy],
                              fill=rgba)
    if alpha is not None and not opaque:
        # decals: paint only where the motif exists; alpha untouched
        mask = Image.fromarray(np.where(alpha > 0, 255, 0).astype(np.uint8))
        clipped = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        clipped.paste(overlay, (0, 0), mask)
        overlay = clipped
        # restore original RGB under fully transparent pixels (no halo)
        arr = np.asarray(out).astype(np.float32) / 255.0
        keep = (alpha == 0)[..., None]
        arr = np.where(keep, orig_rgb, arr)
        out = Image.fromarray((arr * 255).astype(np.uint8), "RGB")
    out = Image.alpha_composite(out.convert("RGBA"), overlay).convert("RGB")

    if im.mode == "RGBA":
        res = out.convert("RGBA")
        res.putalpha(Image.fromarray(alpha))
        return res
    return out


def contact_sheet(paths, dest, cell=112, cols=14):
    rows = math.ceil(len(paths) / cols)
    sheet = Image.new("RGB", (cols * cell, rows * cell), (24, 21, 27))
    for i, p in enumerate(paths):
        im = Image.open(p).convert("RGBA")
        im.thumbnail((cell - 4, cell - 4), Image.LANCZOS)
        bg = Image.new("RGBA", (cell, cell), (44, 40, 48, 255))
        bg.alpha_composite(im, ((cell - im.width) // 2, (cell - im.height) // 2))
        sheet.paste(bg.convert("RGB"), ((i % cols) * cell, (i // cols) * cell))
    sheet.save(dest, quality=86)
    return sheet.size


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="",
                    help="comma-separated substring filters (prototype)")
    ap.add_argument("--sheets-only", action="store_true")
    ap.add_argument("--no-sheets", action="store_true")
    args = ap.parse_args()

    names = sorted(n for n in os.listdir(SPRITES)
                   if n.startswith("btv_tile_") and n.endswith(".png"))
    os.makedirs(BACKUP, exist_ok=True)
    os.makedirs(SHOTS, exist_ok=True)

    # backup originals first; never overwrite an existing backup
    backed = 0
    for n in names:
        dst = os.path.join(BACKUP, n)
        if not os.path.exists(dst):
            shutil.copy2(os.path.join(SPRITES, n), dst)
            backed += 1
    print(f"slice={len(names)} newly_backed_up={backed} backup={BACKUP}")

    if not args.sheets_only:
        pats = [p for p in args.only.split(",") if p]
        todo = [n for n in names if not pats or any(p in n for p in pats)]
        for n in todo:
            src = os.path.join(BACKUP, n)  # always paint from the original
            im = Image.open(src)
            before_alpha = np.asarray(im)[:, :, 3].copy() \
                if im.mode == "RGBA" else None
            out = repaint(n, im)
            assert out.size == im.size and out.mode == im.mode, n
            if before_alpha is not None:
                assert np.array_equal(np.asarray(out)[:, :, 3], before_alpha), n
            out.save(os.path.join(SPRITES, n))
        print(f"repainted={len(todo)}")

    if args.no_sheets:
        return
    before = [os.path.join(BACKUP, n) for n in names]
    after = [os.path.join(SPRITES, n) for n in names]
    print("before sheet", contact_sheet(
        before, os.path.join(SHOTS, "yasmina-before.jpg")))
    print("after sheet", contact_sheet(
        after, os.path.join(SHOTS, "yasmina-after.jpg")))

    # verification: size/mode/alpha exact vs backup; edge mismatch stats
    eb, ea = [], []
    for n in names:
        b, a = Image.open(os.path.join(BACKUP, n)), Image.open(os.path.join(SPRITES, n))
        assert a.size == b.size and a.mode == b.mode, n
        if b.mode == "RGBA":
            assert np.array_equal(np.asarray(a)[:, :, 3],
                                  np.asarray(b)[:, :, 3]), n
            if np.asarray(b)[:, :, 3].min() < 250:
                continue
        eb.append(edge_mismatch(np.asarray(b.convert("RGB"), dtype=np.float32) / 255))
        ea.append(edge_mismatch(np.asarray(a.convert("RGB"), dtype=np.float32) / 255))
    print(f"verified size/mode/alpha exact for {len(names)} tiles")
    print(f"opaque edge mismatch mean before={np.mean(eb):.4f} "
          f"after={np.mean(ea):.4f} max after={np.max(ea):.4f} (n={len(ea)})")


if __name__ == "__main__":
    main()
