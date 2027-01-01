#!/usr/bin/env python3
"""Hand-painted-looking repaint for Beyond the Veil pets/weapons/FX/Jinn slice.

Material-only repaint (generative-painting skill): geometry, dimensions,
anchors and the alpha channel are preserved EXACTLY; only RGB inside the
alpha footprint is reworked -- layered translucent glazes, directional
brush-stroke marks, broken ink contour (light on soft VFX so glow survives),
ember pointillist dabs, ash grain, split-tone dusk grade.

Soft-alpha files (VFX/FX/auras/fog/smoke/lightpools, auto-detected from the
alpha histogram) get no posterisation and only a whisper of contour on
sharp edges, so alpha gradients cannot band or clip (alpha is untouched).
Ground/path tiles get tileable (wrapped) glaze+grain only: no contour, no
directional light, so seams cannot be introduced.

Deterministic: seed = filename hash. Re-running repaints from the backup,
so iteration never compounds. Usage:
    python3 tools/handpainted_pets_fx.py [--sheet-only]
"""
import glob
import hashlib
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/pets_fx")
SHOTS = os.path.join(ROOT, "shots-handpainted")
PATTERNS = ["btv_pet_*.png", "btv_wpn_*.png", "btv_held_*.png",
            "btv_vfx_*.png", "btv_fx_*.png", "btv_jinn_*.png"]

INK = np.array([26.0, 18.0, 22.0])        # deep warm-violet near-black
EMBER = [(255, 166, 66), (255, 116, 40), (255, 205, 110), (232, 84, 32)]
ASH = [(216, 204, 188), (168, 156, 146), (240, 230, 214)]


def slice_files():
    out = []
    for p in PATTERNS:
        out += sorted(glob.glob(os.path.join(SPRITES, p)))
    return out


def rng_for(name):
    seed = int(hashlib.sha256(name.encode()).hexdigest()[:8], 16)
    return np.random.default_rng(seed)


def noise_field(rng, w, h, cells_x, cells_y, tileable=False):
    """Smooth blotch field in [-1,1] from a coarse random grid."""
    gx = max(2, cells_x + (1 if tileable else 0))
    gy = max(2, cells_y + (1 if tileable else 0))
    grid = rng.random((gy, gx)).astype(np.float32)
    if tileable:  # wrap edges so the field tiles seamlessly
        grid[-1, :] = grid[0, :]
        grid[:, -1] = grid[:, 0]
    img = Image.fromarray((grid * 255).astype(np.uint8)).resize(
        (w, h), Image.BICUBIC)
    return np.asarray(img).astype(np.float32) / 127.5 - 1.0


def streak_field(rng, w, h, angle_deg, length, width):
    """Directional brush-streak field: noise stretched along one axis, rotated."""
    diag = int(np.hypot(w, h)) + 8
    gx = max(2, diag // max(4, length))
    gy = max(2, diag // max(2, width))
    grid = (rng.random((gy, gx)) * 255).astype(np.uint8)
    img = Image.fromarray(grid).resize((diag, diag), Image.BICUBIC)
    img = img.rotate(angle_deg, resample=Image.BICUBIC, expand=False)
    x0, y0 = (diag - w) // 2, (diag - h) // 2
    return np.asarray(img.crop((x0, y0, x0 + w, y0 + h))).astype(np.float32) / 127.5 - 1.0


def shift(a, dy, dx):
    out = np.zeros_like(a)
    ys = slice(max(0, dy), a.shape[0] + min(0, dy))
    xs = slice(max(0, dx), a.shape[1] + min(0, dx))
    yt = slice(max(0, -dy), a.shape[0] + min(0, -dy))
    xt = slice(max(0, -dx), a.shape[1] + min(0, -dx))
    out[ys, xs] = a[yt, xt]
    return out


def repaint(path):
    name = os.path.basename(path)
    src = os.path.join(BACKUP, name)
    im = Image.open(src if os.path.exists(src) else path).convert("RGBA")
    w, h = im.size
    arr = np.asarray(im).astype(np.float32)
    rgb, alpha = arr[..., :3].copy(), arr[..., 3]
    a01 = alpha / 255.0
    mask = alpha > 8
    if not mask.any():
        return "empty"
    rng = rng_for(name)

    # --- classify -------------------------------------------------------
    soft_frac = float(((alpha > 8) & (alpha < 245)).sum()) / max(1, int(mask.sum()))
    cat = name.split("_")[1]
    soft = cat in ("vfx", "fx") or soft_frac > 0.35
    tile = ("ground_" in name) or ("worn_path" in name)
    small = max(w, h) <= 48
    scale = max(0.55, min(2.2, max(w, h) / 128.0))  # mark scale follows size

    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    ys, xs = np.nonzero(mask)
    bx0, bx1, by0, by1 = xs.min(), xs.max(), ys.min(), ys.max()
    nx = (xx - bx0) / max(1, bx1 - bx0)
    ny = (yy - by0) / max(1, by1 - by0)

    out = rgb.copy()

    # --- 1. split-tone dusk grade + saturation --------------------------
    grey = lum[..., None] * 255.0
    out = grey + (out - grey) * (1.05 if not soft else 1.03)
    shadow_tint = np.array([0.94, 0.90, 1.08])   # violet-brown shadows
    light_tint = np.array([1.06, 1.00, 0.90])    # amber lights
    t = np.clip(lum, 0, 1)[..., None]
    out *= shadow_tint * (1 - t) + light_tint * t

    # --- 2. layered glazes (blotch fields, irregular edges) -------------
    glaze = (0.55 * noise_field(rng, w, h, max(2, w // 42), max(2, h // 42), tile)
             + 0.30 * noise_field(rng, w, h, max(3, w // 18), max(3, h // 18), tile)
             + 0.15 * noise_field(rng, w, h, max(4, w // 8), max(4, h // 8), tile))
    strength = 0.09 if soft else 0.14
    out *= (1.0 + glaze[..., None] * strength)
    # warm/cool divided-colour glaze: warm where blotch +, cool where -
    warm = np.array([1.025, 0.995, 0.96]); cool = np.array([0.97, 0.995, 1.035])
    g = np.clip(glaze, -1, 1)[..., None]
    out *= np.where(g > 0, 1 + (warm - 1) * g, 1 + (cool - 1) * -g) * (0.7 if soft else 1.0) \
        + (0.3 if soft else 0.0)

    # directional form light (top-left), skipped for tiles/soft glow
    if not tile and not soft:
        form = (0.5 - nx) * 0.10 + (0.5 - ny) * 0.14
        out *= (1.0 + form[..., None])

    # --- 3. gouache value steps (solid only; never on VFX gradients) ----
    if not soft and not small:
        levels = 14.0
        quant = np.round(out / 255.0 * levels) / levels * 255.0
        out = out * 0.82 + quant * 0.18

    # --- 4. brush-stroke fields (two directions, broken bands) ----------
    for angle, amp in ((-28, 0.055), (52, 0.032)):
        st = streak_field(rng, w, h, angle + rng.uniform(-12, 12),
                          int(26 * scale), max(2, int(5 * scale)))
        if not soft:  # harden into visible stroke bands
            st = np.tanh(st * 2.2)
        out *= (1.0 + st[..., None] * amp * (0.45 if soft else 1.0))

    out = np.clip(out, 0, 255)
    canvas = Image.fromarray(np.dstack([out, alpha]).astype(np.uint8), "RGBA")
    draw = ImageDraw.Draw(canvas, "RGBA")

    # interior = eroded mask, so strokes/dabs never spill past silhouette
    er = max(1, int(round(2 * scale)))
    interior = np.asarray(Image.fromarray((mask * 255).astype(np.uint8))
                          .filter(ImageFilter.MinFilter(2 * er + 1))) > 0
    if tile:
        interior = mask
    iy, ix = np.nonzero(interior)

    # --- 5. explicit tactile strokes, colour sampled from the form ------
    if len(iy) and not tile:
        n_strokes = int(min(380, max(30, len(iy) / (70 if soft else 38))))
        base = np.asarray(canvas).astype(np.float32)[..., :3]
        for _ in range(n_strokes):
            i = rng.integers(len(iy)); cy, cx = int(iy[i]), int(ix[i])
            col = base[cy, cx]
            lighten = rng.random() < 0.45
            f = rng.uniform(1.06, 1.22) if lighten else rng.uniform(0.76, 0.92)
            c = tuple(int(min(255, v * f)) for v in col)
            ang = np.deg2rad(-28 + rng.uniform(-38, 38))
            ln = rng.uniform(5, 15) * scale * (0.6 if small else 1.0)
            dx, dy = np.cos(ang) * ln / 2, np.sin(ang) * ln / 2
            a_stroke = int(rng.uniform(16, 46) * (0.55 if soft else 1.0))
            draw.line([cx - dx, cy - dy, cx + dx, cy + dy],
                      fill=c + (a_stroke,), width=max(1, int(round(rng.uniform(1, 1.8) * scale))))

    # --- 6. ember / ash pointillist dabs (on bright areas) --------------
    if len(iy) and not tile:
        bright = lum[iy, ix]
        sat = (rgb.max(2) - rgb.min(2))[iy, ix] / 255.0
        weight = np.clip(bright * 1.3 + sat * 0.5 - 0.55, 0, None)
        n_dabs = int(min(70, max(4, len(iy) / (220 if soft else 420))))
        if weight.sum() > 0:
            pick = rng.choice(len(iy), size=min(n_dabs, len(iy)),
                              p=weight / weight.sum())
            for i in pick:
                cy, cx = int(iy[i]), int(ix[i])
                orig = rgb[cy, cx]
                if orig[0] > orig[2] + 24 and rng.random() < 0.8:
                    c = EMBER[rng.integers(len(EMBER))]
                elif rng.random() < 0.35:
                    c = ASH[rng.integers(len(ASH))]
                else:  # divided-colour dab in the form's own hue, lit
                    c = tuple(int(min(255, v * rng.uniform(1.25, 1.6))) for v in orig)
                r = rng.uniform(0.5, 1.15) * scale
                a_dab = int(rng.uniform(24, 62) * (0.8 if soft else 1.0))
                draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c + (a_dab,))

    arr2 = np.asarray(canvas).astype(np.float32)
    out = arr2[..., :3]

    # --- 7. ink contour (broken, thick-thin) + ember rim ----------------
    if not tile:
        solid = alpha > 200
        neigh_min = np.minimum(np.minimum(shift(alpha, 1, 0), shift(alpha, -1, 0)),
                               np.minimum(shift(alpha, 0, 1), shift(alpha, 0, -1)))
        edge = solid & (neigh_min < 160)                    # sharp silhouette edge
        inner = solid & (np.asarray(Image.fromarray((solid * 255).astype(np.uint8))
                                    .filter(ImageFilter.MinFilter(5))) == 0) & ~edge
        boil = 0.5 + 0.5 * noise_field(rng, w, h, max(4, w // 10), max(4, h // 10))
        broken = np.clip(boil * 1.5 - lum * 0.55, 0.12, 1.0)  # breaks where light hits
        k_edge = (0.22 if soft else 0.68) * broken
        k_inner = (0.06 if soft else 0.24) * broken
        for band, k in ((edge, k_edge), (inner, k_inner)):
            kk = (band * k)[..., None]
            out = out * (1 - kk) + INK * kk
        # rim light on top/left silhouette
        rim = solid & ((shift(alpha, 1, 0) < 160) | (shift(alpha, 0, 1) < 160))
        if not soft:
            kk = (rim * 0.24 * broken)[..., None]
            out = out * (1 - kk) + np.array([255.0, 178.0, 96.0]) * kk

    # --- 8. ash grain + speckle (dithered, alpha-scaled) ----------------
    grain = rng.normal(0, 4.2 if not soft else 2.8, (h, w)).astype(np.float32)
    out += grain[..., None] * a01[..., None]
    speck = rng.random((h, w))
    out[speck > 0.9992] *= 1.18
    out[speck < 0.0008] *= 0.80

    # restore untouched RGB where (near-)transparent; alpha exact
    keep = alpha <= 8
    out[keep] = rgb[keep]
    final = np.dstack([np.clip(out, 0, 255), alpha]).astype(np.uint8)
    Image.fromarray(final, "RGBA").save(path)
    return "soft" if soft else ("tile" if tile else "solid")


def contact_sheet(files, dest, from_backup):
    """Representative grid: 10 per category, dusk ground, labels."""
    by_cat = {}
    for f in files:
        by_cat.setdefault(os.path.basename(f).split("_")[1], []).append(f)
    picks = []
    for cat in ["pet", "wpn", "held", "vfx", "fx", "jinn"]:
        lst = by_cat.get(cat, [])
        if lst:
            idx = np.linspace(0, len(lst) - 1, min(10, len(lst))).astype(int)
            picks += [lst[i] for i in idx]
    cols, tile_px, label_h = 10, 118, 22
    rows = (len(picks) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tile_px, rows * (tile_px + label_h)), (26, 20, 18))
    d = ImageDraw.Draw(sheet)
    for n, f in enumerate(picks):
        cx, cy = (n % cols) * tile_px, (n // cols) * (tile_px + label_h)
        # subtle checker so alpha reads
        for yy in range(0, tile_px, 16):
            for xx in range(0, tile_px, 16):
                if (xx // 16 + yy // 16) % 2:
                    d.rectangle([cx + xx, cy + yy, cx + xx + 15, cy + yy + 15],
                                fill=(36, 28, 24))
        src = os.path.join(BACKUP, os.path.basename(f)) if from_backup else f
        im = Image.open(src).convert("RGBA")
        im.thumbnail((tile_px - 8, tile_px - 8), Image.LANCZOS)
        sheet.paste(im, (cx + (tile_px - im.width) // 2, cy + (tile_px - im.height) // 2), im)
        label = os.path.basename(f).replace("btv_", "").replace(".png", "")[:24]
        d.text((cx + 3, cy + tile_px + 4), label, fill=(214, 196, 170))
    os.makedirs(SHOTS, exist_ok=True)
    sheet.save(dest, quality=88)
    return len(picks)


def main():
    files = slice_files()
    os.makedirs(BACKUP, exist_ok=True)
    backed = 0
    for f in files:
        dest = os.path.join(BACKUP, os.path.basename(f))
        if not os.path.exists(dest):
            shutil.copy2(f, dest)
            backed += 1
    print(f"slice={len(files)} newly_backed_up={backed} backup={BACKUP}")
    n = contact_sheet(files, os.path.join(SHOTS, "petsfx-before.jpg"), from_backup=True)
    print(f"before sheet: {n} tiles")
    if "--sheet-only" in sys.argv:
        return
    counts = {}
    for f in files:
        kind = repaint(f)
        counts[kind] = counts.get(kind, 0) + 1
    print("repainted:", counts, "total", sum(counts.values()))
    # verify: dimensions + alpha identical to backup for every file
    bad = []
    for f in files:
        a = Image.open(os.path.join(BACKUP, os.path.basename(f))).convert("RGBA")
        b = Image.open(f).convert("RGBA")
        if a.size != b.size or not np.array_equal(np.asarray(a)[..., 3],
                                                 np.asarray(b)[..., 3]):
            bad.append(os.path.basename(f))
    print("verify dims+alpha exact:", "ALL OK" if not bad else f"BAD {bad}")
    n = contact_sheet(files, os.path.join(SHOTS, "petsfx-after.jpg"), from_backup=False)
    print(f"after sheet: {n} tiles")


if __name__ == "__main__":
    main()
