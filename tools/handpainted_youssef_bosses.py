#!/usr/bin/env python3
"""Youssef — hand-painted-looking repaint of btv_boss_*.png ONLY.

Geometry vs material (generative-painting skill): silhouette, dimensions,
alpha (incl. L4 underlay/rim fixes), anchors and registration are preserved
EXACTLY (verified per file); only the material layer is repainted:
  1. value design  — S-curve + midtone lift for separation from dusk ground
  2. glaze layers  — warm key wash, cool shadow glaze, highlight glaze,
                     accent (flame) glaze, cool ground bounce; irregular
                     seeded blotch fields, never vector-flat
  3. brush strokes — directional tapered strokes following form, shadow
                     hatching, dry-brush highlights; clipped inside alpha
  4. ink contour   — thick-thin deep warm near-black inside the silhouette,
                     thickness boils per frame (seeded), broken on lit side;
                     internal edges inked thinly
  5. rim light     — inner rim in the boss's region flame colour on the
                     light side (upper-left), faint bounce below
  6. grain/dabs    — fine ash grain + sparse pointillist ember dabs,
                     re-seeded per frame (line boil; body never moves)

Idempotent: always repaints FROM backups/pre-handpainted-20270101/youssef/
(created once, never overwritten), so re-runs don't compound.
Usage: handpainted_youssef_bosses.py [--before-only]
"""
import glob, hashlib, math, os, re, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.expanduser("~/workspace/graphic-design-office")
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/youssef")
SHOTS = os.path.join(ROOT, "shots-handpainted")

# Region flame colour per boss (L4 rim colours kept where L4 defined them).
FLAME = {
    "albanna": (255, 190, 110), "alghawwas": (90, 230, 215),
    "almalik_alsabi": (255, 215, 130), "almarid": (150, 170, 255),
    "almutakabbir": (255, 150, 90), "haris_aljisr": (255, 170, 90),
    "katib_alahd": (255, 205, 140), "nassaj_alzill": (190, 140, 255),
    "qabid_alramad": (255, 140, 80), "qalb_aljidhr": (150, 255, 170),
    "warden_anvil": (255, 160, 80), "warden_balcony": (200, 190, 255),
    "warden_canyon": (255, 185, 105), "warden_drowned": (90, 215, 200),
    "warden_nebula": (185, 150, 255), "warden_reed": (150, 240, 180),
    "warden_salt": (190, 235, 255), "warden_waste_deep": (255, 130, 110),
}
INK = np.array([16.0, 11.0, 14.0])          # deep warm near-black, not #000
SHADOW_GLAZE = np.array([38.0, 30.0, 62.0])  # cool violet shadow
BOUNCE = np.array([52.0, 66.0, 74.0])        # cool ground bounce
DUSK = (34, 27, 34)                          # contact-sheet ground


def boss_of(name):
    m = re.match(r"btv_boss_(.+?)_(attack|death|hurt|idle|move|telegraph|sheet)", name)
    return m.group(1) if m else "haris_aljisr"


def seed_of(name):
    return int(hashlib.sha256(("youssef-boss:" + name).encode()).hexdigest()[:8], 16)


def noise_field(rng, w, h, cells):
    small = rng.random((cells, cells)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    f = np.asarray(im).astype(np.float32) / 255.0
    return (f - f.min()) / max(1e-6, f.max() - f.min())


def erode(mask_im, k):
    return np.asarray(mask_im.filter(ImageFilter.MinFilter(k))).astype(np.float32) / 255.0


def blend(rgb, colour, weight):
    """Alpha-blend rgb (HxWx3 float) toward colour with HxW weight 0..1."""
    w = np.clip(weight, 0, 1)[..., None]
    return rgb * (1 - w) + np.asarray(colour, np.float32) * w


def screen(rgb, colour, weight):
    c = np.asarray(colour, np.float32)
    w = np.clip(weight, 0, 1)[..., None]
    return rgb + (255 - rgb) * (c / 255.0) * w


def repaint(im, name):
    w, h = im.size
    s = max(0.25, min(w, h) / 256.0)          # mark scale follows sprite size
    rng = np.random.default_rng(seed_of(name))
    flame = np.array(FLAME.get(boss_of(name), (255, 175, 100)), np.float32)
    arr = np.asarray(im).astype(np.float32)
    rgb, alpha = arr[..., :3].copy(), arr[..., 3]
    mask = alpha / 255.0
    solid = alpha > 32  # faded death frames count
    if solid.sum() < 16:
        return im
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    mean_lum = float(lum[solid].mean())

    # ---- 1. value design: lift dark bosses off the dusk ground ----------
    # Stronger lift the darker the boss; highlights protected (flame stays hot).
    lift = float(np.clip(0.62 - mean_lum, 0.10, 0.42))
    x = rgb / 255.0
    x = x + lift * x * (1 - x) * 1.55                       # midtone lift
    x = np.clip(x + 0.10 * np.sin((x - 0.5) * math.pi) * x, 0, 1)  # gentle S
    rgb = x * 255.0
    grey = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2])[..., None]
    rgb = np.clip(grey + (rgb - grey) * 1.16, 0, 255)       # saturation
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0

    # seeded blotch fields (glaze edges + line boil), per frame
    blotch = noise_field(rng, w, h, 7)
    blotch2 = noise_field(rng, w, h, 13)
    boil = noise_field(rng, w, h, 21)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    key = np.clip(1.15 - (xx / max(w, 1) * 0.55 + yy / max(h, 1) * 0.75), 0, 1)  # light UL

    # ---- 2. glaze layers -------------------------------------------------
    rgb = screen(rgb, flame * 0.55 + 40, 0.20 * key * (0.45 + 0.55 * blotch) * mask)
    shadow_w = np.clip(0.85 - lum * 1.5, 0, 1) * (0.35 + 0.65 * blotch2)
    rgb = blend(rgb, SHADOW_GLAZE, 0.34 * shadow_w * mask)                # shadow glaze
    rgb = screen(rgb, np.array([255.0, 236.0, 200.0]),
                 0.22 * np.clip(lum - 0.45, 0, 1) * key * (0.4 + 0.6 * blotch) * mask)
    sat = (rgb.max(2) - rgb.min(2)) / 255.0
    rgb = blend(rgb, flame, 0.20 * np.clip(sat - 0.18, 0, 1) * (0.4 + 0.6 * blotch2) * mask)
    rgb = screen(rgb, BOUNCE, 0.16 * np.clip(yy / max(h, 1) - 0.55, 0, 1)
                 * np.clip(0.8 - lum, 0, 1) * mask)                        # ground bounce
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0

    # ---- 3. brush strokes (overlay, clipped inside eroded alpha) --------
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    thr = 200 if (alpha > 200).sum() >= 64 else 40   # faded death frames
    ys, xs = np.nonzero(alpha > thr)
    area = len(xs)
    base_rgb = np.clip(rgb, 0, 255)

    def stroke(px, py, ang, length, width, colour, a):
        dx, dy = math.cos(ang), math.sin(ang)
        nx, ny = -dy * width / 2, dx * width / 2
        tip = (px + dx * length, py + dy * length)
        d.polygon([(px + nx, py + ny), (px - nx, py - ny), tip], fill=colour + (a,))

    n_strokes = int(np.clip(area / 55, 90, 950))
    for _ in range(n_strokes):
        i = rng.integers(area); px, py = float(xs[i]), float(ys[i])
        # flow: diagonal form-following + tangent around centre + jitter
        tang = math.atan2(py - h / 2, px - w / 2) + math.pi / 2
        ang = 0.55 * (-0.65) + 0.45 * tang + rng.normal(0, 0.35)
        local = base_rgb[int(py), int(px)]
        delta = rng.choice([-1, 1]) * rng.uniform(16, 44)
        col = np.clip(local + delta + (flame - local) * rng.uniform(0, 0.10), 0, 255)
        stroke(px, py, ang, rng.uniform(9, 26) * s + 3, rng.uniform(2.2, 5.2) * s + 0.8,
               tuple(int(c) for c in col), int(rng.uniform(48, 96)))
    # shadow hatching
    sh = np.nonzero((alpha > thr) & (lum < 0.34))
    if len(sh[0]):
        for _ in range(int(np.clip(len(sh[0]) / 90, 20, 320))):
            i = rng.integers(len(sh[0])); px, py = float(sh[1][i]), float(sh[0][i])
            stroke(px, py, 0.72 + rng.normal(0, 0.12), rng.uniform(7, 15) * s + 2,
                   rng.uniform(1.4, 2.6) * s + 0.6,
                   tuple(int(c) for c in INK + rng.uniform(0, 14)), int(rng.uniform(46, 92)))
    # dry-brush highlights on lit/bright form
    hi = np.nonzero((alpha > thr) & (lum > 0.42) & (key > 0.45))
    if len(hi[0]):
        for _ in range(int(np.clip(len(hi[0]) / 70, 16, 300))):
            i = rng.integers(len(hi[0])); px, py = float(hi[1][i]), float(hi[0][i])
            col = np.clip(base_rgb[int(py), int(px)] * 1.25 + flame * 0.22, 0, 255)
            stroke(px, py, -0.65 + rng.normal(0, 0.3), rng.uniform(6, 16) * s + 2,
                   rng.uniform(1.6, 3.4) * s + 0.6,
                   tuple(int(c) for c in col), int(rng.uniform(52, 105)))
    # pointillist ember dabs in saturated/bright areas
    em = np.nonzero((alpha > thr) & (sat > 0.22) & (lum > 0.30))
    if len(em[0]):
        for _ in range(int(np.clip(len(em[0]) / 160, 8, 130))):
            i = rng.integers(len(em[0])); px, py = float(em[1][i]), float(em[0][i])
            r = rng.uniform(0.8, 2.4) * s + 0.5
            col = np.clip(flame * rng.uniform(0.85, 1.1), 0, 255)
            d.ellipse([px - r, py - r, px + r, py + r],
                      fill=tuple(int(c) for c in col) + (int(rng.uniform(70, 150)),))

    ov = np.asarray(overlay).astype(np.float32)
    mask_im = Image.fromarray(alpha.astype(np.uint8))
    inner = erode(mask_im, 5 if min(w, h) >= 128 else 3)
    ov[..., 3] *= np.clip(inner * 1.4, 0, 1)          # never paint the contour/alpha edge
    a_ov = (ov[..., 3] / 255.0)[..., None]
    rgb = rgb * (1 - a_ov) + ov[..., :3] * a_ov

    # ---- 4/5. ink contour (boiling) + flame rim, inside silhouette ------
    k1 = 3
    e1 = erode(mask_im, k1)
    e2 = erode(mask_im, 7 if min(w, h) >= 128 else 5)
    e3 = erode(mask_im, 11 if min(w, h) >= 128 else 7)
    band_ink = np.clip(mask - e1, 0, 1)
    band_boil = np.clip(e1 - e2, 0, 1) * np.clip((boil - 0.42) * 2.4, 0, 1)  # variable thickness
    band_rim = np.clip(e1 - e3, 0, 1)
    # outward normal from blurred alpha gradient
    blur = np.asarray(mask_im.filter(ImageFilter.GaussianBlur(3))).astype(np.float32)
    gy, gx = np.gradient(blur)
    norm = np.hypot(gx, gy) + 1e-5
    nx, ny = -gx / norm, -gy / norm
    rim_f = np.clip((nx * -0.55 + ny * -0.84 - 0.08) * 1.9, 0, 1)   # faces UL light
    bounce_f = np.clip((ny - 0.35) * 1.8, 0, 1)
    rim_w = band_rim * rim_f * (0.55 + 0.45 * boil)
    rgb = screen(rgb, flame, 0.62 * rim_w)
    rgb = screen(rgb, BOUNCE * 1.5, 0.20 * band_rim * bounce_f)
    ink_w = np.clip(band_ink * 0.92 + band_boil * 0.55, 0, 1)
    ink_w *= 1.0 - 0.58 * np.clip(band_ink * rim_f * 1.6, 0, 1)      # broken where light hits
    ink_w *= 1.0 - 0.78 * np.clip((sat - 0.22) * 2.2, 0, 1)          # protect telegraph/hurt signal colour
    rgb = blend(rgb, INK, ink_w * np.clip(mask * 1.6, 0, 1))
    # thin internal ink on strong form edges
    lum2 = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    gy2, gx2 = np.gradient(lum2)
    edge = np.clip((np.hypot(gx2, gy2) - 0.10) * 3.2, 0, 1) * np.clip(e2 * 1.5, 0, 1)
    rgb = blend(rgb, INK + 10, 0.30 * edge * (0.5 + 0.5 * boil))

    # L4 semi-transparent fringe: keep it dark ink, never a pale halo
    fringe = np.clip(1.0 - alpha / 200.0, 0, 1) * (alpha > 0)
    fringe *= 1.0 - 0.8 * np.clip((sat - 0.22) * 2.2, 0, 1)
    rgb = blend(rgb, INK + flame * 0.10, 0.82 * fringe)

    # ---- 6. ash grain (seeded per frame -> boils) ------------------------
    grain = rng.normal(0, 6.5, (h, w)).astype(np.float32)
    speckle = (rng.random((h, w)) < 0.004) * rng.choice([-1, 1], (h, w)) * rng.uniform(18, 38)
    rgb = np.clip(rgb + (grain + speckle)[..., None] * mask[..., None], 0, 255)

    out = np.zeros((h, w, 4), np.uint8)
    out[..., :3] = np.where(alpha[..., None] > 0, np.clip(rgb, 0, 255), 0).astype(np.uint8)
    out[..., 3] = alpha.astype(np.uint8)              # alpha EXACTLY preserved
    return Image.fromarray(out, "RGBA")


def pick_frames(src_dir):
    """One row per boss: idle/move/attack/telegraph/hurt/death (v04 pref)."""
    rows = []
    for boss in sorted(FLAME):
        cells = []
        for act in ("idle", "move_1", "attack", "telegraph", "hurt", "death_1"):
            cands = sorted(glob.glob(os.path.join(src_dir, f"btv_boss_{boss}_{act}_v*.png")))
            cands.sort(key=lambda p: (0 if p.endswith("_v04.png") else 1, p))
            cells.append(cands[0] if cands else None)
        if any(cells):
            rows.append((boss, cells))
    return rows


def contact_sheet(src_dir, dest, title):
    rows = pick_frames(src_dir)
    cell, label = 132, 118
    W, H = label + cell * 6, 34 + cell * len(rows)
    sheet = Image.new("RGB", (W, H), DUSK)
    d = ImageDraw.Draw(sheet)
    # dusk ground texture so value separation is judged honestly
    rng = np.random.default_rng(7)
    tex = np.asarray(sheet).astype(np.float32)
    tex += rng.normal(0, 4, (H, W))[..., None]
    sheet = Image.fromarray(np.clip(tex, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(sheet)
    d.text((10, 10), title, fill=(235, 220, 195))
    for r, (boss, cells) in enumerate(rows):
        y = 34 + r * cell
        d.text((8, y + cell // 2 - 6), boss, fill=(220, 205, 180))
        for c, path in enumerate(cells):
            if not path:
                continue
            im = Image.open(path).convert("RGBA")
            im.thumbnail((cell - 8, cell - 8), Image.LANCZOS)
            sheet.paste(im, (label + c * cell + (cell - im.width) // 2,
                             y + (cell - im.height) // 2), im)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    sheet.save(dest, quality=86)
    print("sheet", dest, sheet.size, os.path.getsize(dest) // 1024, "KB")


def main():
    files = sorted(glob.glob(os.path.join(SPRITES, "btv_boss_*.png")))
    assert files, "no boss sprites"
    os.makedirs(BACKUP, exist_ok=True)
    made = 0
    for f in files:                                   # backup once, never overwrite
        dest = os.path.join(BACKUP, os.path.basename(f))
        if not os.path.exists(dest):
            shutil.copy2(f, dest); made += 1
    print(f"boss files={len(files)} backup_new={made} backup_total="
          f"{len(glob.glob(os.path.join(BACKUP, '*.png')))}")
    contact_sheet(BACKUP, os.path.join(SHOTS, "youssef-before.jpg"),
                  "YOUSSEF BOSSES BEFORE (dusk ground) idle/move/attack/telegraph/hurt/death")
    if "--before-only" in sys.argv:
        return
    bad = 0
    for f in files:
        name = os.path.basename(f)
        src = Image.open(os.path.join(BACKUP, name)).convert("RGBA")
        out = repaint(src, name)
        out.save(f, optimize=True)
        chk = Image.open(f).convert("RGBA")
        if chk.size != src.size or not np.array_equal(np.asarray(chk)[..., 3],
                                                      np.asarray(src)[..., 3]):
            bad += 1; print("MISMATCH", name)
    print(f"repainted={len(files)} alpha/dim mismatches={bad}")
    contact_sheet(SPRITES, os.path.join(SHOTS, "youssef-after.jpg"),
                  "YOUSSEF BOSSES AFTER hand-painted (dusk ground) idle/move/attack/telegraph/hurt/death")


if __name__ == "__main__":
    main()
