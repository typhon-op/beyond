#!/usr/bin/env python3
"""Hand-painted-looking repaint for Beyond the Veil monster sprites (btv_mon_*.png).

House recipe (generative-painting + hand-painted-animation skills):
geometry/alpha/anchors provably unchanged (alpha channel copied verbatim,
only RGB of alpha>0 pixels is repainted); material replaced with
  - inner/outer flame value steps (depth+luminance ramp, noise-dithered edges)
  - 3 translucent glaze layers (shadow / mid scumble / highlight dry-brush)
    with irregular seeded noise edges
  - directional brush strokes following form (upward flicks on flame)
  - pointillist ember dabs on flame bodies
  - ink contour with seeded per-frame boil (thickness varies, alpha never moves)
  - rim light on the lit (top-left) edge, ink on shadow edge
  - ash grain / speckle
  - telegraph red ring: saturation/value lifted, body pixels adjacent to the
    ring darkened (occlusion) so the ring separates by value.

Flat cartoon species (low unique-colour ratio, plus named flame species)
get the full treatment; already-painted species get a gentle unifying glaze
so their detail survives. Deterministic: seed = filename hash.

Usage:
  handpainted_mon.py                 # backup (once) + repaint all from backup
  handpainted_mon.py --proto DIR     # repaint idle_v04 set into DIR only
  handpainted_mon.py --sheets        # write before/after contact sheets
Re-running always repaints FROM the backup, so iterations never compound.
"""
import argparse, glob, hashlib, math, os, re, shutil, sys
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/mon")
SHOTS = os.path.join(ROOT, "shots-handpainted")
PATTERN = "btv_mon_*.png"

# species whose bodies are flame/ember or flat geometric: full treatment
FLAME_SPECIES = {"jamra_zahifa": 1.0, "nafikh_aljamr": 0.95, "saratan_alnuhas": 0.85}
INK = np.array([24.0, 15.0, 20.0])          # deep warm near-black, never #000
RIM = np.array([255.0, 186.0, 112.0])       # ember-copper rim
FLAME_RAMP = np.array([                     # outer -> core value steps
    [104, 18, 10], [168, 38, 12], [224, 84, 16],
    [248, 148, 32], [255, 206, 92], [255, 240, 190]], dtype=float)


def seed_of(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:8], 16)


def species_of(name):
    m = re.match(r"btv_mon_(.+?)_(idle|move|hurt|telegraph|death|attack)", name)
    return m.group(1) if m else name


def smooth_noise(rng, h, w, cells):
    """Low-res random field upscaled smoothly -> irregular glaze edges."""
    small = rng.random((max(2, cells), max(2, cells))).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.asarray(im, dtype=float) / 255.0


def depth_map(mask, cap=14):
    """Approx distance-to-edge by iterative erosion (4-neighbour)."""
    depth = np.zeros(mask.shape, dtype=np.int32)
    cur = mask.copy()
    for d in range(1, cap + 1):
        er = cur.copy()
        er[1:, :] &= cur[:-1, :]; er[:-1, :] &= cur[1:, :]
        er[:, 1:] &= cur[:, :-1]; er[:, :-1] &= cur[:, 1:]
        depth[cur & ~er] = d
        cur = er
        if not cur.any():
            break
    depth[cur] = cap
    return depth


def dilate(mask, steps):
    cur = mask.copy()
    for _ in range(steps):
        nxt = cur.copy()
        nxt[1:, :] |= cur[:-1, :]; nxt[:-1, :] |= cur[1:, :]
        nxt[:, 1:] |= cur[:, :-1]; nxt[:, :-1] |= cur[:, 1:]
        cur = nxt
    return cur


_SPECIES_FLAT = {}

def species_flat(sp):
    """Flatness judged once per species on its largest idle frame, so every
    size/version/pose of a species gets the same treatment strength."""
    if sp in _SPECIES_FLAT:
        return _SPECIES_FLAT[sp]
    cands = sorted(glob.glob(os.path.join(BACKUP, f"btv_mon_{sp}_idle_*.png")))
    flat = FLAME_SPECIES.get(sp, 0.0)
    if cands:
        f = max(cands, key=lambda p: Image.open(p).size[0])
        a = np.asarray(Image.open(f).convert("RGBA")).astype(float)
        px = a[a[..., 3] > 200][:, :3]
        uniq = len(np.unique(px.astype(np.uint8).reshape(-1, 3), axis=0)) / max(1, len(px))
        flat = max(flat, float(np.clip((0.62 - uniq) / 0.35, 0.0, 1.0)))
    _SPECIES_FLAT[sp] = flat
    return flat


def repaint(path):
    name = os.path.basename(path)
    rng = np.random.default_rng(seed_of(name))
    src = Image.open(path).convert("RGBA")
    arr = np.asarray(src).astype(float)
    rgb, alpha = arr[..., :3].copy(), arr[..., 3]
    h, w = alpha.shape
    mask = alpha > 8
    if mask.sum() < 20:
        return src, 0.0
    scale = max(w, h) / 128.0                      # stroke scale vs 128px master
    lum = rgb @ np.array([0.299, 0.587, 0.114])
    depth = depth_map(mask)
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    xn, yn = xx / max(w - 1, 1), yy / max(h - 1, 1)

    # --- flatness -> treatment strength -------------------------------------
    flat = species_flat(species_of(name))
    strength = 0.30 + 0.70 * flat                  # painted: gentle, flat: full

    # --- flame mask ----------------------------------------------------------
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    flame = mask & (r > 125) & (r > g * 1.45) & (g >= b * 0.9) & ((r - b) > 95)
    if species_of(name) in FLAME_SPECIES:
        flame |= mask & (r > 90) & ((r - b) > 40) & (r >= g)

    # --- glaze layers --------------------------------------------------------
    n1 = smooth_noise(rng, h, w, 5)                # broad wash
    n2 = smooth_noise(rng, h, w, 11)               # scumble
    n3 = smooth_noise(rng, h, w, 23)               # dry-brush tooth
    light = np.clip(1.10 - 0.38 * xn - 0.30 * yn, 0.62, 1.12)   # lit top-left
    shadow_glaze = (0.80 + 0.28 * n1) * (0.72 + 0.38 * light)
    strong_glaze = (0.64 + 0.66 * n1) * (0.58 + 0.58 * light)
    shadow_glaze = shadow_glaze * (1 - flat) + strong_glaze * flat
    gk = 0.40 + 0.38 * flat
    out = rgb * (1 - gk) + rgb * shadow_glaze[..., None] * gk
    # cool violet-brown shadow tint where dark, warm scumble where mid
    dark = mask & (lum < 90)
    out[dark] = out[dark] * 0.82 + np.array([38.0, 26.0, 48.0]) * 0.18 * strength
    mid = mask & (lum >= 90) & (lum < 190)
    scumble = (0.92 + 0.16 * n2)[..., None]
    out[mid] = out[mid] * (1 - 0.5 * strength) + out[mid] * scumble[mid] * (0.5 * strength)
    # highlight dry-brush: broken light where bright and tooth catches
    hi = mask & (lum >= 150) & (n3 > 0.55)
    lift = ((n3 - 0.55) * 0.55 * strength)[..., None]
    out[hi] = out[hi] * (1 - lift[hi]) + np.minimum(255, out[hi] * 1.22 + 14) * lift[hi]

    # --- value steps: flame ramp / stepped luminance for flat bodies --------
    if flame.any():
        t = np.clip(depth / 13.0, 0, 1) * 0.40 + np.clip(lum / 255.0, 0, 1) * 0.30
        t = np.clip(t + (n2 - 0.5) * 0.34 + (n3 - 0.5) * 0.14, 0, 1)  # dithered edges
        pos = t * (len(FLAME_RAMP) - 1)
        lo = np.floor(pos).astype(int); frac = (pos - lo)[..., None]
        stepped = FLAME_RAMP[lo] * (1 - frac) + FLAME_RAMP[np.minimum(lo + 1, len(FLAME_RAMP) - 1)] * frac
        k = (0.62 * strength) if flat > 0.5 else 0.35
        out[flame] = out[flame] * (1 - k) + stepped[flame] * k
    if flat > 0.35:
        body = mask & ~flame
        q = np.round(lum / 36.0) * 36.0
        ratio = np.where(lum > 4, q / np.maximum(lum, 4), 1.0)
        k = 0.52 * flat
        out[body] = out[body] * (1 - k) + out[body] * np.clip(ratio, 0.55, 1.7)[body][:, None] * k

    # --- brush strokes + ember dabs (drawn, then masked by alpha) -----------
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    if flat > 0.35:  # large translucent tonal patches break flat fills
        pys, pxs = np.nonzero(mask & (depth >= 3) & (lum > 55))
        if len(pys):
            for i in rng.integers(0, len(pys), int(64 * flat) + 16):
                x, y = int(pxs[i]), int(pys[i])
                base = rgb[y, x].copy()
                base = base * rng.uniform(0.62, 1.38) + rng.uniform(-16, 26, 3)
                rad = rng.uniform(6, 23) * max(scale, 0.45)
                dr.ellipse([x - rad, y - rad * 0.72, x + rad, y + rad * 0.72],
                           fill=tuple(int(np.clip(c, 0, 255)) for c in base)
                           + (int(rng.uniform(30, 74)),))
    ys, xs = np.nonzero(mask & (depth >= 2) & (lum > 58))
    n_strokes = int(min(700, max(50, len(ys) / 19)) * (0.5 + strength))
    if len(ys):
        idx = rng.integers(0, len(ys), n_strokes)
        for i in idx:
            x, y = int(xs[i]), int(ys[i])
            base = rgb[y, x]
            shift = rng.uniform(-52, 56) * (0.55 + 0.65 * flat)
            col = tuple(int(np.clip(c + shift + rng.uniform(-10, 10), 0, 255)) for c in base)
            if flame[y, x]:
                ang = math.radians(rng.uniform(-125, -55))       # upward flame flick
                length = rng.uniform(8, 21) * max(scale, 0.45)
            else:
                ang = math.radians(rng.uniform(-55, -15) if rng.random() < 0.7
                                   else rng.uniform(15, 50))     # form hatching
                length = rng.uniform(7, 18) * max(scale, 0.45)
            dr.line([x, y, x + length * math.cos(ang), y + length * math.sin(ang)],
                    fill=col + (int(rng.uniform(20, 58) * (0.5 + strength)),),
                    width=max(1, int(round(rng.uniform(1.7, 3.8) * max(scale, 0.5)))))
    # pointillist ember dabs on flame bodies
    fys, fxs = np.nonzero(flame & (depth >= 1) & (lum > 78))
    if len(fys):
        n_dabs = int(min(260, len(fys) / 24) * (0.4 + strength))
        dab_cols = [(255, 214, 110), (255, 160, 52), (238, 96, 26), (150, 34, 14), (255, 244, 200)]
        for i in rng.integers(0, len(fys), n_dabs):
            x, y = int(fxs[i]), int(fys[i])
            rad = rng.uniform(0.6, 1.8) * max(scale, 0.5)
            c = dab_cols[rng.integers(0, len(dab_cols))]
            dr.ellipse([x - rad, y - rad, x + rad, y + rad],
                       fill=c + (int(rng.uniform(34, 98)),))
    ov = np.asarray(overlay).astype(float)
    oa = (ov[..., 3:4] / 255.0) * mask[..., None]
    out = out * (1 - oa) + ov[..., :3] * oa

    # --- ink contour (seeded boil) + rim ------------------------------------
    boil = smooth_noise(rng, h, w, 17)             # per-frame: thickness varies
    edge = mask & (depth == 1)
    edge2 = mask & (depth == 2) & (boil > 0.62 - 0.25 * flat)
    # lit-side edge (transparent above/left) gets rim, shadow edge gets ink
    transp = ~mask
    lit_edge = edge.copy()
    lit_edge[1:, :] &= transp[:-1, :] | lit_edge[1:, :]
    above = np.zeros_like(mask); above[1:, :] = transp[:-1, :]
    left = np.zeros_like(mask); left[:, 1:] = transp[:, :-1]
    lit_edge = edge & (above | left)
    ink_edge = (edge & ~lit_edge) | edge2
    broken = (lum > 185) & (xn < 0.55)             # contour breaks where light hits
    ink_k = np.clip((0.42 + 0.45 * strength) * (0.82 + 0.36 * boil), 0, 0.92)
    ink_k = np.where(broken, ink_k * 0.35, ink_k)
    m = ink_edge
    out[m] = out[m] * (1 - ink_k[m][:, None]) + INK * ink_k[m][:, None]
    sat_px = rgb[mask & ((rgb.max(2) - rgb.min(2)) > 45)]
    mean_col = sat_px.mean(0) if len(sat_px) > 30 else RIM
    if mean_col[2] > mean_col[0] * 1.15 and mean_col[1] > mean_col[0]:
        rim_base = np.array([150.0, 226.0, 232.0])       # teal/ice bodies
    elif mean_col[2] > mean_col[0] * 1.15:
        rim_base = np.array([196.0, 150.0, 255.0])       # violet bodies
    else:
        rim_base = RIM
    rim_col = np.where(flame[..., None], np.array([255.0, 196.0, 96.0]), rim_base)
    rim_k = np.clip(0.20 + 0.30 * strength, 0, 0.52) * (0.78 + 0.44 * n1)
    m = lit_edge & ~broken
    out[m] = out[m] * (1 - rim_k[m][:, None]) + rim_col[m] * rim_k[m][:, None]
    # internal detail lines: darken strong internal gradients a touch
    gx = np.zeros_like(lum); gx[:, 1:] = np.abs(lum[:, 1:] - lum[:, :-1])
    gy = np.zeros_like(lum); gy[1:, :] = np.abs(lum[1:, :] - lum[:-1, :])
    detail = mask & (depth >= 3) & (np.maximum(gx, gy) > 55)
    out[detail] *= (1 - 0.22 * strength)

    # --- telegraph red ring: value separation -------------------------------
    if "telegraph" in name:
        ring = mask & (r > 70) & (r > g * 1.8) & (r > b * 1.8) & (yy > h * 0.60)
        if ring.sum() > 0.004 * mask.sum():
            near = dilate(ring, max(2, int(round(3 * max(scale, 0.5))))) & mask & ~ring
            out[near] *= 0.66                       # occlusion shadow beside ring
            lift_ring = np.array([214.0, 44.0, 26.0])
            out[ring] = out[ring] * 0.45 + lift_ring * 0.55
            top = ring & above                      # bright upper lip of the ring
            out[top] = out[top] * 0.4 + np.array([255.0, 110.0, 66.0]) * 0.6

    # --- ash grain + speckle --------------------------------------------------
    grain = rng.normal(0, 0.020 + 0.026 * strength, (h, w))[..., None]
    out = out * (1 + grain)
    speck = (rng.random((h, w)) < 0.004 * (0.5 + strength)) & mask
    out[speck] = out[speck] * 0.68 + np.array([214.0, 196, 168.0]) * 0.32
    speck2 = (rng.random((h, w)) < 0.0035 * (0.5 + strength)) & mask
    out[speck2] *= 0.55

    # bright eyes/glows survive
    glow = mask & (lum > 215)
    out[glow] = out[glow] * 0.45 + rgb[glow] * 0.55

    out = np.clip(out, 0, 255)
    result = np.dstack([np.where(mask[..., None], out, rgb), alpha[..., None]])
    return Image.fromarray(result.astype(np.uint8), "RGBA"), flat


def ensure_backup(files):
    os.makedirs(BACKUP, exist_ok=True)
    made = 0
    for f in files:
        dst = os.path.join(BACKUP, os.path.basename(f))
        if not os.path.exists(dst):
            shutil.copy2(f, dst); made += 1
    return made


def contact_sheet(src_dir, out_path, label):
    # 30 species idle (largest version) + flat/flame species telegraph+hurt
    best = {}
    for f in sorted(glob.glob(os.path.join(src_dir, "btv_mon_*_idle_*.png"))):
        sp = species_of(os.path.basename(f))
        score = (Image.open(f).size[0], f)
        if sp not in best or score > best[sp][0]:
            best[sp] = (score, f)
    items = [best[k][1] for k in sorted(best)]
    for sp in ("jamra_zahifa", "nafikh_aljamr", "saratan_alnuhas",
               "ayn_alzill", "raqis_aldukhan", "frost_wolf"):
        for pose in ("telegraph_v04", "hurt_v04"):
            p = os.path.join(src_dir, f"btv_mon_{sp}_{pose}.png")
            if os.path.exists(p):
                items.append(p)
    cols, cell = 6, 168
    rows = math.ceil(len(items) / cols)
    sheet = Image.new("RGB", (cols * cell, rows * (cell + 20) + 26), (26, 21, 30))
    dr = ImageDraw.Draw(sheet)
    dr.text((8, 6), label, fill=(240, 226, 196))
    for i, f in enumerate(items):
        im = Image.open(f).convert("RGBA")
        im.thumbnail((cell - 14, cell - 14), Image.LANCZOS)
        x, y = (i % cols) * cell, 26 + (i // cols) * (cell + 20)
        sheet.paste(im, (x + (cell - im.width) // 2, y + 2), im)
        dr.text((x + 4, y + cell - 4), os.path.basename(f)[8:-4][:30], fill=(226, 214, 192))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    sheet.save(out_path, quality=88)
    return len(items), os.path.getsize(out_path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--proto", metavar="DIR", help="repaint idle_v04 set into DIR")
    ap.add_argument("--sheets", action="store_true", help="write contact sheets")
    args = ap.parse_args()
    files = sorted(glob.glob(os.path.join(SPRITES, PATTERN)))
    print(f"{len(files)} monster sprites")
    made = ensure_backup(files)
    print(f"backup: {BACKUP} ({made} newly copied, "
          f"{len(glob.glob(os.path.join(BACKUP, PATTERN)))} total)")

    if args.proto:
        os.makedirs(args.proto, exist_ok=True)
        todo = sorted(glob.glob(os.path.join(BACKUP, "btv_mon_*_idle_v04.png")))
        todo += sorted(glob.glob(os.path.join(BACKUP, "btv_mon_*_telegraph_v04.png")))
        for f in todo:
            im, flat = repaint(f)
            im.save(os.path.join(args.proto, os.path.basename(f)))
        n, size = contact_sheet(args.proto, "/tmp/mon-proto-after.jpg", "PROTO after")
        print(f"proto: {len(todo)} frames -> {args.proto}; sheet {n} cells {size}B")
        return

    flats = []
    for f in files:
        src = os.path.join(BACKUP, os.path.basename(f))
        im, flat = repaint(src)
        orig = Image.open(src)
        assert im.size == orig.size, f
        assert np.array_equal(np.asarray(im)[..., 3], np.asarray(orig.convert('RGBA'))[..., 3]), f
        im.save(f)
        flats.append(flat)
    print(f"repainted {len(files)} frames in place; "
          f"full-treatment(flat>0.5)={sum(1 for x in flats if x > 0.5)}, "
          f"gentle={sum(1 for x in flats if x <= 0.5)}")

    if args.sheets:
        for src_dir, fn, label in [(BACKUP, "mon-before.jpg", "monsters BEFORE (idle + flame/flat telegraph/hurt)"),
                                   (SPRITES, "mon-after.jpg", "monsters AFTER hand-painted repaint")]:
            n, size = contact_sheet(src_dir, os.path.join(SHOTS, fn), label)
            print(f"{fn}: {n} cells, {size}B")


if __name__ == "__main__":
    main()
