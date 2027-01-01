#!/usr/bin/env python3
"""Omar — hand-painted-looking (gouache) repaint of Beyond the Veil props.

Slice ONLY: game/assets/sprites/btv_prop_*.png + btv_mx_*.png
Geometry is provably preserved: same dimensions, alpha channel copied
byte-for-byte from the backup original, so silhouette / anchor / footprint
cannot move. Only the material layer is repainted:

  value sculpt -> form shading (distance-field pseudo-normals, light from
  upper-left) -> pooled translucent glazes (multi-octave value noise,
  warm light / cool violet shadow split) -> form-following brush strokes
  (tangent to luminance/distance gradients; shadow hatching, dry-brush
  highlights) -> wobbling thick-thin ink contour + internal ink lines ->
  rim light (ember / teal / violet by local hue) + cool bounce ->
  ground-contact occlusion -> ash grain + pointillist dabs on bright
  flame/magic pixels.

Flat lollipop/box silhouettes are fixed only by shading/contour (cylindrical
volume from the distance field, broken contour, rim), never by reshaping.

Idempotent: originals are backed up once to
backups/pre-handpainted-20270101/omar/ and every run repaints FROM the
backup, so parameters can be iterated without compounding. Contact sheets
(team-only): shots-handpainted/omar-before.jpg / omar-after.jpg.

Honesty: this is code-painted, hand-painted-LOOKING art (generative-painting
skill), not literal human hand painting. Deterministic per-file seeds.
"""
import hashlib
import math
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
BACKUP = os.path.join(ROOT, "backups", "pre-handpainted-20270101", "omar")
SHOTS = os.path.join(ROOT, "shots-handpainted")

INK = np.array([24.0, 16.0, 22.0])          # deep warm-violet near-black
EMBER = np.array([255.0, 176.0, 92.0])
TEAL = np.array([120.0, 230.0, 214.0])
VIOLET = np.array([178.0, 140.0, 255.0])
COOL_SHADOW = np.array([52.0, 44.0, 84.0])
WARM_LIGHT = np.array([255.0, 214.0, 160.0])


def slice_files():
    out = []
    for name in sorted(os.listdir(SPRITES)):
        if name.endswith(".png") and (name.startswith("btv_prop_")
                                      or name.startswith("btv_mx_")):
            out.append(name)
    return out


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:8], 16)


def value_noise(rng, h, w, cells_y, cells_x, periodic=False):
    """Smooth pooled-glaze field in [0,1] from a coarse random grid."""
    grid = rng.random((cells_y + 1, cells_x + 1)).astype(np.float32)
    if periodic:
        grid[-1, :] = grid[0, :]
        grid[:, -1] = grid[:, 0]
    img = Image.fromarray((grid * 255).astype(np.uint8)).resize(
        (w, h), Image.BICUBIC)
    return np.asarray(img, dtype=np.float32) / 255.0


def blur(a, radius):
    if radius <= 0:
        return a
    img = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))
    img = img.filter(ImageFilter.GaussianBlur(radius))
    return np.asarray(img, dtype=np.float32) / 255.0


def shift_sample(a, dy, dx):
    """Sample field `a` displaced by per-pixel integer offsets (wobble)."""
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w]
    yy = np.clip(yy + dy, 0, h - 1)
    xx = np.clip(xx + dx, 0, w - 1)
    return a[yy, xx]


def repaint(name, im):
    rng = np.random.default_rng(seed_for(name))
    orig_mode = im.mode
    rgba = np.asarray(im.convert("RGBA")).astype(np.float32)
    h, w = rgba.shape[:2]
    alpha = rgba[:, :, 3].copy()
    rgb = rgba[:, :, :3].copy()
    mask = alpha > 8
    if not mask.any():
        return im
    opaque = alpha.min() > 250
    is_tile = opaque and "tile" in name
    # Glow sprites (soft light halos): no contour / occlusion, gentle glaze.
    semi_frac = float(((alpha > 8) & (alpha < 200)).sum()) / max(mask.sum(), 1)
    glow = (alpha.max() < 200) or ("_light" in name and semi_frac > 0.35)

    scale = float(np.clip(min(w, h) / 128.0, 0.35, 2.0))
    lum = (0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1]
           + 0.114 * rgb[:, :, 2]) / 255.0
    sat = (rgb.max(2) - rgb.min(2)) / 255.0

    # ---- 1. value sculpt: gentle S-curve, hue preserved -----------------
    l2 = np.clip(lum + 0.16 * np.sin((lum - 0.5) * math.pi) * lum * (1 - lum)
                 * 4 * 0.25, 0, 1)
    rgb *= (l2 / np.maximum(lum, 1e-3))[:, :, None]
    lum = l2

    # ---- 2. form shading from distance-field pseudo-normals -------------
    dist = ndimage.distance_transform_edt(mask)
    gy, gx = np.gradient(np.clip(dist, 0, 24))
    glen = np.hypot(gx, gy) + 1e-5
    nx, ny = -gx / glen, -gy / glen          # outward normal
    light = np.array([-0.62, -0.78])         # dusk key light, upper-left
    facing = nx * light[0] + ny * light[1]   # +1 lit edge, -1 shadow edge
    band = np.exp(-dist / max(6.0 * scale, 2.0))   # volume lives near edges
    if not is_tile:
        rgb *= (1.0 + 0.30 * facing * band)[:, :, None]
        # broad cylindrical falloff across the whole form (kills flat boxes)
        ys, xs = np.mgrid[0:h, 0:w]
        ys_n = ys / max(h - 1, 1)
        xs_n = xs / max(w - 1, 1)
        rgb *= (1.06 - 0.16 * ys_n - 0.07 * xs_n)[:, :, None]

    # dome volume for big flat shapes (lollipop canopies, box facades,
    # mural slab): light pool upper-left of centroid, shadow lower-right,
    # weighted to deep interior so thin/detailed forms are untouched
    if not is_tile and mask.sum() > 200:
        ys_m, xs_m = np.nonzero(mask)
        cy_m, cx_m = ys_m.mean(), xs_m.mean()
        yy2, xx2 = np.mgrid[0:h, 0:w]
        vx2, vy2 = xx2 - cx_m, yy2 - cy_m
        vn = np.hypot(vx2, vy2) + 1e-5
        dome_dir = -(vx2 / vn) * 0.62 - (vy2 / vn) * 0.78
        interior = np.clip(dist / max(16.0 * scale, 5.0), 0, 1)
        rgb *= (1.0 + 0.26 * dome_dir * interior)[:, :, None]
    # gouache black-lift: shadows sit on violet-brown, never crushed black,
    # so dark nodes/vegetation separate from the dusk ground
    lift = (np.clip(1.0 - lum, 0, 1) ** 2)[:, :, None]
    rgb *= 1.0 + 1.10 * lift * np.clip(0.42 - lum, 0, 0.42)[:, :, None] / 0.42
    rgb += np.array([5.0, 4.0, 8.0]) * lift * mask[:, :, None]
    # mild gouache muting of garish flat saturation (flames keep theirs)
    grey = rgb.mean(2, keepdims=True)
    mute = np.clip(sat - 0.45, 0, 0.55) * 0.18
    mute = np.where(lum > 0.72, mute * 0.3, mute)
    rgb = rgb * (1 - mute[:, :, None]) + grey * mute[:, :, None]

    # ---- 3. pooled translucent glazes -----------------------------------
    glaze = (0.55 * value_noise(rng, h, w, max(2, h // 42), max(2, w // 42),
                                is_tile)
             + 0.30 * value_noise(rng, h, w, max(3, h // 16),
                                  max(3, w // 16), is_tile)
             + 0.15 * value_noise(rng, h, w, max(4, h // 6),
                                  max(4, w // 6), is_tile))
    glaze = (glaze - glaze[mask].mean()) if mask.any() else glaze - 0.5
    rgb *= (1.0 + 0.40 * glaze)[:, :, None]
    # warm light / cool violet shadow split-glaze
    warm_w = np.clip((lum - 0.45) * 1.6, 0, 1) * np.clip(glaze + 0.25, 0, 1)
    cool_w = np.clip((0.5 - lum) * 1.6, 0, 1) * np.clip(0.25 - glaze, 0, 1)
    rgb = rgb * (1 - 0.16 * warm_w[:, :, None]) \
        + WARM_LIGHT * (0.16 * warm_w[:, :, None])
    rgb = rgb * (1 - 0.14 * cool_w[:, :, None]) \
        + COOL_SHADOW * (0.14 * cool_w[:, :, None])

    # ---- 4. form-following brush strokes --------------------------------
    lum_blur = ndimage.gaussian_filter(lum, max(1.0, 2.0 * scale))
    lgy, lgx = np.gradient(lum_blur)
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    area = int(mask.sum())
    detail = float(np.clip(np.hypot(lgx, lgy)[mask].mean() * 9.0, 0, 1)) \
        if mask.any() else 0.0
    n_strokes = int(np.clip(area / (64 * scale + 22), 80, 3600)
                    * (1.0 - 0.45 * detail))
    ys_idx, xs_idx = np.nonzero(mask & (alpha > 110))
    if len(ys_idx) == 0:
        ys_idx, xs_idx = np.nonzero(mask)
    src = np.clip(rgb, 0, 255)
    for _ in range(n_strokes):
        i = rng.integers(0, len(ys_idx))
        y, x = int(ys_idx[i]), int(xs_idx[i])
        # direction: tangent to luminance gradient (along form/edge),
        # blended with distance-field tangent and a default diagonal
        vx, vy = -lgy[y, x], lgx[y, x]
        mag = math.hypot(vx, vy)
        if mag > 1e-4:
            vx, vy = vx / mag, vy / mag
        else:
            vx, vy = 0.8, 0.6
        tx, ty = -ny[y, x], nx[y, x]
        vx, vy = vx * 0.65 + tx * 0.35, vy * 0.65 + ty * 0.35
        m = math.hypot(vx, vy) or 1.0
        vx, vy = vx / m, vy / m
        if rng.random() < 0.5:
            vx, vy = -vx, -vy
        length = float(rng.uniform(7, 20) * scale + 3)
        bend = float(rng.normal(0, 0.16))
        px, py = -vy, vx
        pts = [(x, y),
               (x + vx * length * 0.5 + px * bend * length * 0.5,
                y + vy * length * 0.5 + py * bend * length * 0.5),
               (x + vx * length, y + vy * length)]
        col = src[y, x].astype(float)
        r = rng.random()
        if lum[y, x] < 0.32 and rng.random() < 0.6:
            # shadow hatching: short, dark, ink-tinted
            col = col * 0.45 + INK * 0.55
            pts = [pts[0], pts[1]]
            a = int(rng.uniform(40, 80))
        elif r < 0.5:
            col = col * float(rng.uniform(0.74, 0.92))          # shadow glaze
            a = int(rng.uniform(28, 62))
        elif r < 0.82:
            col = col + (255 - col) * float(rng.uniform(0.10, 0.30))
            a = int(rng.uniform(30, 66))                        # dry-brush hi
        else:
            tint = WARM_LIGHT if rng.random() < 0.5 else COOL_SHADOW
            col = col * 0.72 + tint * 0.28                      # hue glaze
            a = int(rng.uniform(20, 44))
        a = int(a * (1.0 - 0.35 * detail))
        width = max(1, min(3, int(round(rng.uniform(0.8, 2.2) * scale))))
        offsets = [(0, 0)]
        if is_tile:  # keep the path tile seamless
            offsets += [(dx, dy) for dx in (-w, 0, w) for dy in (-h, 0, h)
                        if (dx, dy) != (0, 0)]
        for dx, dy in offsets:
            dr.line([(px_ + dx, py_ + dy) for px_, py_ in pts],
                    fill=(int(col[0]), int(col[1]), int(col[2]), a),
                    width=width, joint="curve")
    ov = np.asarray(overlay).astype(np.float32)
    ov_a = (ov[:, :, 3:4] / 255.0) * (mask[:, :, None] if not is_tile else 1)
    rgb = np.asarray(base).astype(np.float32) * (1 - ov_a) \
        + ov[:, :, :3] * ov_a

    # ---- 5. internal ink lines (wobbling, thick-thin) -------------------
    if not glow:
        edge = np.hypot(lgx, lgy)
        # colour edges too, so hue-only seams (planks, doors) get ink
        for c in range(3):
            cy, cx = np.gradient(ndimage.gaussian_filter(
                src[:, :, c] / 255.0, max(1.0, 1.6 * scale)))
            edge = np.maximum(edge, np.hypot(cx, cy) * 0.8)
        wob = 1
        dy = np.round((value_noise(rng, h, w, 6, 6, is_tile) - 0.5)
                      * 2 * wob).astype(int)
        dx = np.round((value_noise(rng, h, w, 6, 6, is_tile) - 0.5)
                      * 2 * wob).astype(int)
        edge = shift_sample(edge, dy, dx)
        thr = max(np.percentile(edge[mask], 90), 0.14) if mask.any() else 1.0
        ink_w = np.clip((edge - thr) / (thr + 1e-4), 0, 1) ** 0.7
        ink_w *= 0.55 + 0.45 * np.clip(-facing, 0, 1)   # thicker in shadow
        ink_w = np.clip(ink_w, 0, 0.62) * mask
        rgb = rgb * (1 - ink_w[:, :, None]) + INK * ink_w[:, :, None]

    # ---- 6. thick-thin broken ink contour -------------------------------
    if not glow and not is_tile:
        density = ndimage.uniform_filter(mask.astype(np.float32),
                                         size=max(3, int(7 * scale) | 1))
        thick = (0.85 + 0.85 * scale) * (0.75 + 0.55 * np.clip(-facing, 0, 1)
                                       + 0.5 * value_noise(rng, h, w, 8, 8))
        contour = mask & (dist <= thick)
        # broken where rim light hits hardest; weaker on thin structures
        # (grass blades, chains) so they are not blackened whole
        strength = 0.88 * np.clip(density * 1.6, 0.18, 1.0)
        strength *= 1.0 - 0.55 * np.clip(facing, 0, 1) * np.clip(lum, 0, 1)
        cw = np.where(contour, strength, 0.0)
        ink_col = rgb * 0.22 + INK * 0.78
        rgb = rgb * (1 - cw[:, :, None]) + ink_col * cw[:, :, None]

    # ---- 7. rim light + cool bounce --------------------------------------
    if not glow and not is_tile:
        rim_band = mask & (dist <= min(1.2 + 1.6 * scale, 3.6)) & (dist > 0.4)
        dry = np.clip(value_noise(rng, h, w, max(4, h // 9),
                                  max(4, w // 9)) * 1.5 - 0.25, 0, 1)
        rim_w = rim_band * np.clip(facing, 0, 1) ** 1.4 * dry * 0.62
        rim_w *= 1.0 + 1.5 * np.clip(0.32 - lum, 0, 0.32)  # dark forms need rim most
        # rim colour by local hue: teal/cyan -> teal, violet -> violet,
        # everything else ember
        r_, g_, b_ = src[:, :, 0], src[:, :, 1], src[:, :, 2]
        rim_col = np.tile(EMBER, (h, w, 1))
        teal_m = (g_ > r_ + 18) & (b_ > r_)
        viol_m = (b_ > r_ + 25) & (b_ > g_ + 10)
        rim_col[teal_m] = TEAL
        rim_col[viol_m] = VIOLET
        rgb = rgb * (1 - rim_w[:, :, None]) + rim_col * rim_w[:, :, None]
        bounce_w = rim_band * np.clip(-facing, 0, 1) * 0.10 * dry
        rgb = rgb * (1 - bounce_w[:, :, None]) \
            + COOL_SHADOW * 2.2 * bounce_w[:, :, None]

    # ---- 8. ground-contact occlusion --------------------------------------
    if not glow and not is_tile:
        occ = np.zeros((h, w), np.float32)
        depth = max(4.0, 14.0 * scale)
        for x in range(w):
            col = np.nonzero(mask[:, x])[0]
            if len(col) == 0:
                continue
            bottom = col.max()
            yy = np.arange(max(0, int(bottom - depth)), bottom + 1)
            occ[yy, x] = np.maximum(
                occ[yy, x],
                np.clip(1 - (bottom - yy) / depth, 0, 1) ** 1.6)
        occ *= mask
        rgb *= (1 - 0.30 * occ)[:, :, None]
        # crevice occlusion: near-boundary + internal edge
        crev = np.exp(-dist / max(2.0 * scale, 1.0)) * mask
        rgb *= (1 - 0.12 * crev)[:, :, None]

    # ---- 9. ash grain + pointillist dabs ----------------------------------
    grain = rng.normal(0, 0.045, (h, w)).astype(np.float32)
    grain += (value_noise(rng, h, w, max(6, h // 4), max(6, w // 4),
                          is_tile) - 0.5) * 0.10
    rgb *= (1 + grain)[:, :, None]
    # speckle: sparse ash flecks, light and dark
    speck = rng.random((h, w))
    light_fleck = (speck > 0.9985) & mask & (lum > 0.12)
    dark_fleck = (speck < 0.0015) & mask
    rgb[light_fleck] = rgb[light_fleck] * 0.72 + 235 * 0.28
    rgb[dark_fleck] = rgb[dark_fleck] * 0.4 + INK * 0.6
    # divided-colour dabs on bright saturated (flame/magic) pixels
    leaf = mask & (src[:, :, 1] > src[:, :, 0] + 8) \
        & (src[:, :, 1] >= src[:, :, 2]) & (lum > 0.05) & (lum < 0.5)
    if leaf.sum() > 40:
        dab_l = (rng.random((h, w)) > 0.90) & leaf
        rgb[dab_l] = np.clip(rgb[dab_l] * np.array([0.85, 1.45, 0.9]) + 10,
                             0, 255)
        dab_d = (rng.random((h, w)) < 0.06) & leaf
        rgb[dab_d] = rgb[dab_d] * 0.62
    hot = mask & (lum > 0.55) & (sat > 0.35)
    if hot.sum() > 12:
        dab = (rng.random((h, w)) > 0.93) & hot
        rgb[dab] = np.clip(rgb[dab] * 1.25 + 26, 0, 255)
        dab2 = (rng.random((h, w)) < 0.05) & hot
        rgb[dab2] = rgb[dab2] * 0.72

    rgb = np.clip(rgb, 0, 255)
    rgb[alpha == 0] = 0                       # no colour fringe in void
    out = np.dstack([rgb, alpha]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    if orig_mode == "RGB":
        img = img.convert("RGB")
    return img


def contact_sheet(names, src_dir, out_path, title):
    cols, cell_w, cell_h, label_h = 12, 132, 132, 15
    rows = math.ceil(len(names) / cols)
    sheet = Image.new("RGB", (cols * cell_w, rows * (cell_h + label_h) + 26),
                      (34, 28, 40))           # perpetual-dusk ground
    dr = ImageDraw.Draw(sheet)
    dr.text((8, 6), title, fill=(232, 214, 190))
    for i, name in enumerate(names):
        cx, cy = (i % cols) * cell_w, 26 + (i // cols) * (cell_h + label_h)
        dr.rectangle([cx, cy, cx + cell_w - 1, cy + cell_h + label_h - 1],
                     outline=(74, 62, 88))
        im = Image.open(os.path.join(src_dir, name)).convert("RGBA")
        im.thumbnail((cell_w - 10, cell_h - 10), Image.LANCZOS)
        sheet.paste(im, (cx + (cell_w - im.width) // 2,
                         cy + (cell_h - im.height) // 2), im)
        label = name.replace("btv_", "").replace(".png", "")
        dr.text((cx + 3, cy + cell_h + 2), label[:24], fill=(196, 182, 205))
    os.makedirs(SHOTS, exist_ok=True)
    sheet.save(out_path, quality=86)
    return out_path, sheet.size


def main():
    names = slice_files()
    print(f"slice: {len(names)} files")
    os.makedirs(BACKUP, exist_ok=True)
    backed = 0
    for name in names:
        dst = os.path.join(BACKUP, name)
        if not os.path.exists(dst):           # backup ONCE, never overwrite
            shutil.copy2(os.path.join(SPRITES, name), dst)
            backed += 1
    print(f"backed up {backed} new originals -> {BACKUP} "
          f"({len(os.listdir(BACKUP))} total in backup)")

    before, size = contact_sheet(
        names, BACKUP, os.path.join(SHOTS, "omar-before.jpg"),
        f"Omar props BEFORE ({len(names)}) — team only")
    print("before sheet:", before, size)

    changed = 0
    for name in names:
        src = Image.open(os.path.join(BACKUP, name))
        out = repaint(name, src)
        # geometry proof: dimensions + alpha identical to original
        assert out.size == src.size, name
        a_src = np.asarray(src.convert("RGBA"))[:, :, 3]
        a_out = np.asarray(out.convert("RGBA"))[:, :, 3]
        assert np.array_equal(a_src, a_out), f"alpha changed: {name}"
        before_rgb = np.asarray(src.convert("RGBA"))[:, :, :3].astype(int)
        after_rgb = np.asarray(out.convert("RGBA"))[:, :, :3].astype(int)
        if np.abs(before_rgb - after_rgb).max() > 2:
            changed += 1
        out.save(os.path.join(SPRITES, name))
    print(f"repainted {len(names)} files ({changed} visibly changed), "
          "alpha+dims verified identical for all")

    after, size = contact_sheet(
        names, SPRITES, os.path.join(SHOTS, "omar-after.jpg"),
        f"Omar props AFTER hand-painted ({len(names)}) — team only")
    print("after sheet:", after, size)


if __name__ == "__main__":
    sys.exit(main())
