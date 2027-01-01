#!/usr/bin/env python3
"""Youssef+Zineb — directional up/down variants for the 18 v04 bosses ONLY.

Lucas order: add up/down sprites. For every btv_boss_* (incl. wardens) with
_idle_v04 / _move_1_v04 / _move_2_v04 in game/assets/sprites/, create
  <boss>_<state>_down_v04.png   front view facing camera
  <boss>_<state>_up_v04.png     BACK view (no face / no eyes)
18 bosses x 3 states x 2 directions = 108 PNGs. Missing states are reported,
never invented. Originals are only read, never written. No game code touched.

Method (generative-painting + hand-painted-animation skills, text-only):
geometry vs material — canvas, alpha (exact, per-pixel) and anchor are
preserved; only the material layer changes. Deterministic: seeded per file,
same input -> same output. Hand-painted-LOOKING code painting, not literal
human hand painting.

DOWN (front): the v04 boss already faces the camera, so this is a painted
variation, not a copy: warm frontal key glaze, seeded directional brush
strokes sampled from the boss's own colours, dry-brush highlights, fine ash
grain, faint warm rim. Face/eyes/glows stay. Never byte-identical.

UP (back): a dorsal repaint inside the same silhouette:
  1. darker dorsal value design (darken + desaturate + cool shadow glaze)
     with a soft highlight knee so eyes/glow spots cannot shine through;
  2. a tapered cloak/armour panel down the centre (head -> hem): its fill is
     the boss's own material sampled compressed/shifted/offset (a plain
     mirror would restore symmetric centre features), which destroys facial
     symmetry/features while keeping the painted material, glazed toward a
     dark dorsal tone sampled from the boss's palette, with residual glow
     inside the panel glazed down too;
  3. back-of-head/hood mass at the top of the panel with vertical hair/cloak
     strand strokes — no face, no eyes;
  4. spine seam with stitch dashes, shoulder-mantle arc, curved armour-plate
     bands across the upper back, vertical cloak folds with light/shadow sides;
  5. bright-spot suppression outside the panel (eye-spots, canopy lights,
     web glints) so no stray "eyes" survive on wings/fans/canopies;
  6. warm rim light just inside the silhouette (boss flame colour), ink
     contour on the outermost edge, ground occlusion at the hem, ash grain,
     seeded brush strokes throughout (line boil per frame, body registered).

Usage: make_boss_updown.py [--verify-only]
Writes the 108 PNGs beside the originals and contact sheets to
shots-updown/bosses-{1,2,3}.jpg (team-only).
"""
import hashlib
import math
import os
import re
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.expanduser("~/workspace/graphic-design-office")
SPRITES = os.path.join(ROOT, "game/assets/sprites")
SHOTS = os.path.join(ROOT, "shots-updown")
STATES = ("idle", "move_1", "move_2")
DUSK = (34, 27, 34)  # contact-sheet ground
INK = np.array([16.0, 11.0, 14.0], np.float32)        # deep warm near-black
SHADOW_GLAZE = np.array([36.0, 30.0, 60.0], np.float32)  # cool violet shadow

# Region flame colour per boss (same family as tools/handpainted_youssef_bosses.py).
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
# Warm rim for the back view: flame colour warmed toward ember, per task.
EMBER = np.array([255.0, 166.0, 92.0], np.float32)


def seed_of(name):
    return int(hashlib.sha256(("boss-updown:" + name).encode()).hexdigest()[:8], 16)


def discover():
    """18 bosses with idle/move states; report any missing state."""
    pat = re.compile(r"^(btv_boss_.+?)_(idle|move_1|move_2)_v04\.png$")
    bosses = {}
    for f in sorted(os.listdir(SPRITES)):
        m = pat.match(f)
        if m:
            bosses.setdefault(m.group(1), set()).add(m.group(2))
    missing = []
    for boss in sorted(bosses):
        for st in STATES:
            if st not in bosses[boss]:
                missing.append(f"{boss}_{st}_v04.png")
    return sorted(bosses), missing


def noise_field(rng, w, h, cells):
    small = rng.random((cells, cells)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    f = np.asarray(im).astype(np.float32) / 255.0
    return (f - f.min()) / max(1e-6, f.max() - f.min())


def blend(rgb, colour, weight):
    w = np.clip(weight, 0, 1)[..., None]
    return rgb * (1 - w) + np.asarray(colour, np.float32) * w


def screen(rgb, colour, weight):
    c = np.asarray(colour, np.float32)
    w = np.clip(weight, 0, 1)[..., None]
    return rgb + (255 - rgb) * (c / 255.0) * w


def smoothstep(a, b, x):
    # b < a is a reversed edge (1 inside, 0 outside); keep the sign
    denom = (b - a) if abs(b - a) > 1e-6 else 1e-6
    t = np.clip((x - a) / denom, 0, 1)
    return t * t * (3 - 2 * t)


def erode_f(alpha_im, k):
    return np.asarray(alpha_im.filter(ImageFilter.MinFilter(k))).astype(np.float32) / 255.0


def brush_strokes(rgb, alpha, rng, n, angle_fn, len_rng=(8, 26), alpha_rng=(16, 52),
                  lighten=0.5):
    """Seeded tapered strokes, colours sampled from the image itself, clipped
    to the silhouette. angle_fn(x, y) -> radians (0 = +x, pi/2 = down)."""
    h, w = alpha.shape
    solid = np.argwhere(alpha > 40)
    if len(solid) == 0:
        return rgb
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    base = np.clip(rgb, 0, 255)
    for _ in range(n):
        y, x = solid[rng.integers(len(solid))]
        ang = angle_fn(x, y) + rng.normal(0, 0.28)
        length = rng.uniform(*len_rng)
        dx, dy = math.cos(ang) * length, math.sin(ang) * length
        col = base[y, x].astype(np.float32)
        if rng.random() < lighten:      # dry-brush highlight stroke
            col = col + (255 - col) * rng.uniform(0.10, 0.34)
        else:                            # shadow hatching stroke
            col = col * rng.uniform(0.55, 0.85)
        a = int(rng.uniform(*alpha_rng))
        width = int(rng.integers(2, 5))
        # tapered: full width first half, thinner second half, slight bow
        mx, my = x + dx * 0.5 + rng.normal(0, 1.6), y + dy * 0.5 + rng.normal(0, 1.6)
        c = tuple(int(v) for v in np.clip(col, 0, 255)) + (a,)
        dr.line([x, y, mx, my], fill=c, width=width)
        dr.line([mx, my, x + dx, y + dy], fill=c, width=max(1, width - 1))
    ov = np.asarray(overlay).astype(np.float32)
    mask = (alpha / 255.0)[..., None]
    wgt = (ov[..., 3:4] / 255.0) * mask
    return rgb * (1 - wgt) + ov[..., :3] * wgt


def grain(rgb, alpha, rng, amount=7.0, speckles=260):
    h, w = alpha.shape
    mask = alpha / 255.0
    noise = (rng.random((h, w)).astype(np.float32) - 0.5) * 2 * amount
    rgb = rgb + noise[..., None] * mask[..., None]
    solid = np.argwhere(alpha > 40)
    for _ in range(speckles):  # ash motes: sparse light/dark dabs
        y, x = solid[rng.integers(len(solid))]
        delta = rng.uniform(18, 46) * (1 if rng.random() < 0.45 else -1)
        rgb[y, x] = np.clip(rgb[y, x] + delta, 0, 255)
    return rgb


def finish(rgb, orig_rgb, alpha):
    """Restore exact alpha; keep original RGB where fully transparent."""
    out = np.clip(rgb, 0, 255)
    out[alpha == 0] = orig_rgb[alpha == 0]
    return Image.fromarray(np.dstack([out, alpha]).astype(np.uint8), "RGBA")


def make_down(im, boss, state):
    """Front view: warm frontal painted variation of the v04 original."""
    name = f"{boss}_{state}_down_v04"
    rng = np.random.default_rng(seed_of(name))
    arr = np.asarray(im).astype(np.float32)
    rgb, alpha = arr[..., :3].copy(), arr[..., 3]
    h, w = alpha.shape
    mask = alpha / 255.0
    flame = np.array(FLAME.get(boss.replace("btv_boss_", ""), (255, 175, 100)), np.float32)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    blotch = noise_field(rng, w, h, 9)
    boil = noise_field(rng, w, h, 21)

    # warm frontal key: brightest upper-centre, falling to the edges/hem
    cx, cy = w * 0.5, h * 0.38
    dist = np.sqrt(((xx - cx) / (w * 0.62)) ** 2 + ((yy - cy) / (h * 0.72)) ** 2)
    key = np.clip(1.05 - dist, 0, 1) * (0.55 + 0.45 * blotch)
    rgb = screen(rgb, np.array([255.0, 226.0, 188.0]), 0.16 * key * mask)
    rgb = screen(rgb, flame, 0.07 * key * mask)                       # flame kiss
    # gentle saturation so the front reads alive against dusk
    grey = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2])[..., None]
    rgb = np.clip(grey + (rgb - grey) * 1.07, 0, 255)
    # cool shadow glaze low / at the hem (ground bounce, occlusion)
    hem = smoothstep(0.72, 1.0, yy / h)
    rgb = blend(rgb, SHADOW_GLAZE, 0.16 * hem * (0.5 + 0.5 * blotch) * mask)
    # painted variation: strokes following form (mostly vertical/diagonal)
    rgb = brush_strokes(rgb, alpha, rng, 850,
                        lambda x, y: math.pi / 2 + 0.35 * math.sin(x / 47.0),
                        len_rng=(7, 22), alpha_rng=(14, 44), lighten=0.55)
    # faint warm rim inside the silhouette, stronger up top
    alpha_im = Image.fromarray(alpha.astype(np.uint8))
    rim_band = np.clip(mask - erode_f(alpha_im, 5), 0, 1)
    rim_w = rim_band * (0.35 + 0.65 * np.clip(1 - yy / h, 0, 1)) * (0.6 + 0.4 * boil)
    rgb = screen(rgb, flame * 0.7 + EMBER * 0.3, 0.34 * rim_w)
    rgb = grain(rgb, alpha, rng, amount=6.0)
    return finish(rgb, arr[..., :3], alpha)


def make_up(im, boss, state):
    """Back view: dorsal cloak/armour repaint, no face, no eyes."""
    name = f"{boss}_{state}_up_v04"
    rng = np.random.default_rng(seed_of(name))
    arr = np.asarray(im).astype(np.float32)
    orig, alpha = arr[..., :3].copy(), arr[..., 3]
    h, w = alpha.shape
    mask = alpha / 255.0
    solid = alpha > 40
    flame = np.array(FLAME.get(boss.replace("btv_boss_", ""), (255, 175, 100)), np.float32)
    rim_col = flame * 0.45 + EMBER * 0.55          # warm rim, boss-tinted
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    blotch = noise_field(rng, w, h, 8)
    blotch2 = noise_field(rng, w, h, 15)
    boil = noise_field(rng, w, h, 23)

    ys, xs = np.where(solid)
    top, bottom = ys.min(), ys.max()
    left, right = xs.min(), xs.max()
    cx = float(xs.mean())
    half_w = max(20.0, (right - left) / 2.0)
    u = (xx - cx) / half_w                          # -1..1 across the body
    v = (yy - top) / max(1.0, float(bottom - top))  # 0 head .. 1 hem

    # palette sampled from the boss itself (dorsal tones stay in-family)
    px = orig[solid]
    median_col = np.median(px, axis=0)
    dark_col = np.percentile(px, 22, axis=0)
    dorsal = np.clip(median_col * 0.52 + dark_col * 0.30 + SHADOW_GLAZE * 0.18, 0, 255)
    dorsal_light = np.clip(median_col * 0.78 + rim_col * 0.10, 0, 255)

    # ---- 1. darker dorsal base + highlight knee (kills eye/glow shine) ----
    rgb = orig * 0.72
    grey = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2])[..., None]
    rgb = grey + (rgb - grey) * 0.76                # desaturate: back in shade
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    knee = smoothstep(0.42, 0.78, lum)             # soft rolloff above midtone
    rgb = rgb * (1 - 0.52 * knee[..., None]) + dorsal[None, None, :] * (0.30 * knee[..., None])
    rgb = blend(rgb, SHADOW_GLAZE, 0.20 * np.clip(0.8 - lum * 1.4, 0, 1)
                * (0.4 + 0.6 * blotch2) * mask)    # cool shadow glaze

    # ---- 2. dorsal cloak/armour panel (head -> hem, tapered) --------------
    # half-width profile of the panel along v: hood, shoulders, waist, hem
    prof_v = np.array([0.0, 0.10, 0.20, 0.42, 0.70, 0.92, 1.0])
    prof_w = np.array([0.36, 0.44, 0.52, 0.50, 0.54, 0.48, 0.38])
    panel_hw = np.interp(v, prof_v, prof_w)
    panel = smoothstep(1.0, 0.72, np.abs(u) / np.maximum(panel_hw, 1e-3))
    panel *= smoothstep(-0.02, 0.05, v) * smoothstep(1.0, 0.94, v)
    panel = np.clip(panel, 0, 1) * mask

    # panel fill: boss material sampled compressed toward the spine, shifted
    # sideways and offset far vertically (head <- torso side material,
    # chest <- legs, hem <- upper body). A plain mirror would bring symmetric
    # centre features (porthole eye, furnace, chest glow) straight back, so
    # the mapping must break symmetry as well as position.
    src_x = np.clip((cx + (xx - cx) * 0.42 + 30
                     + 16 * np.sin(yy / 27.0 + blotch * 2.6)).astype(int), 0, w - 1)
    src_y = np.where(v < 0.68, yy + 54, yy - 72).astype(int)
    src_y = np.clip(src_y + (12 * (blotch2 - 0.5)).astype(int), 0, h - 1)
    scrambled = orig[src_y, src_x] * 0.60
    sgrey = (0.299 * scrambled[..., 0] + 0.587 * scrambled[..., 1]
             + 0.114 * scrambled[..., 2])[..., None]
    scrambled = sgrey + (scrambled - sgrey) * 0.72
    fill = scrambled * 0.68 + dorsal[None, None, :] * 0.32
    # cloak folds: vertical light/shadow ribs, wobbling with the blotch field
    fold_phase = u * 6.5 + 1.7 * blotch + 0.8 * np.sin(v * 5.0)
    folds = 0.5 + 0.5 * np.sin(fold_phase * math.pi)
    fill = fill * (0.86 + 0.24 * (folds * (0.55 + 0.45 * blotch2))[..., None])
    fill = blend(fill, dorsal_light, 0.12 * np.clip(folds - 0.62, 0, 1) * 2.2)
    fill = blend(fill, INK, 0.20 * np.clip(0.30 - folds, 0, 1) * 2.4)
    # head/hood mass: darker, smoother (back of head, no face)
    hood = smoothstep(0.24, 0.10, v)
    fill = blend(fill, dorsal * 0.72, 0.55 * hood)
    # hood/head zone takes the panel at near-full strength (face must go);
    # the body panel is lighter so painted armour/cloak detail survives
    strength = panel * (0.72 + 0.26 * smoothstep(0.30, 0.12, v))
    rgb = rgb * (1 - strength[..., None]) + fill * strength[..., None]
    # residual glow inside the panel (furnace/chest ember sampled into the
    # fill) is glazed down to dorsal tone; structure/rim below re-add only
    # deliberate warm accents, never eye-shaped shine
    lum_p = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    sat_p = (rgb.max(axis=2) - rgb.min(axis=2)) / 255.0
    glow_p = np.clip(smoothstep(0.34, 0.62, lum_p)
                     + 0.8 * smoothstep(0.30, 0.60, sat_p) * smoothstep(0.26, 0.52, lum_p),
                     0, 1)
    rgb = blend(rgb, dorsal * 0.9, 0.68 * glow_p * panel)

    # ---- 3. back structure painted over the panel --------------------------
    # spine seam: dark centre line with lighter stitch dashes
    seam = np.exp(-((u / 0.045) ** 2)) * panel * smoothstep(0.10, 0.20, v)
    rgb = blend(rgb, INK, 0.36 * seam)
    stitch = seam * (0.5 + 0.5 * np.sin(v * 150.0)) ** 6
    rgb = screen(rgb, dorsal_light, 0.28 * stitch)
    # shoulder mantle: dark arc band across the upper back + lit lower edge
    mantle_c = 0.20 + 0.11 * (u ** 2)
    mantle = np.exp(-(((v - mantle_c) / 0.060) ** 2)) * panel
    rgb = blend(rgb, dorsal * 0.55, 0.35 * mantle)
    mantle_edge = np.exp(-(((v - mantle_c - 0.055) / 0.018) ** 2)) * panel
    rgb = screen(rgb, rim_col, 0.26 * mantle_edge * (0.6 + 0.4 * boil))
    # armour-plate arcs across the upper/mid back (curved bands, lit below)
    for pv in (0.36, 0.52):
        arc = pv + 0.06 * (u ** 2)
        band = np.exp(-(((v - arc) / 0.024) ** 2)) * panel
        rgb = blend(rgb, INK, 0.24 * band * (0.7 + 0.3 * blotch2))
        lit = np.exp(-(((v - arc - 0.028) / 0.014) ** 2)) * panel
        rgb = screen(rgb, dorsal_light, 0.18 * lit)
    # hem scallops / tattered cloak edge shading near the bottom
    hem = smoothstep(0.84, 0.99, v) * panel
    rgb = blend(rgb, INK, 0.30 * hem * (0.5 + 0.5 * np.sin(u * 22.0 + blotch * 3.0)))

    # ---- 4. bright-spot suppression outside the panel ----------------------
    lum2 = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    sat = (rgb.max(axis=2) - rgb.min(axis=2)) / 255.0
    glow = np.clip(smoothstep(0.44, 0.80, lum2) + 0.85 * smoothstep(0.34, 0.68, sat)
                   * smoothstep(0.30, 0.62, lum2), 0, 1)
    rgb = blend(rgb, dorsal * 0.85, 0.84 * glow * (1 - panel) * mask)

    # ---- 5. brushwork: fold strokes, hair strands, general hatching --------
    rgb = brush_strokes(rgb, alpha, rng, 950,
                        lambda x, y: math.pi / 2 + 0.30 * math.sin(x / 41.0 + y / 90.0),
                        len_rng=(9, 30), alpha_rng=(16, 50), lighten=0.42)
    # long vertical cloak-fold strokes inside the panel
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    for _ in range(90):
        fu = rng.uniform(-0.5, 0.5)
        fv0 = rng.uniform(0.06, 0.55)
        fv1 = min(0.98, fv0 + rng.uniform(0.18, 0.45))
        pts = []
        for t in np.linspace(0, 1, 9):
            vv = fv0 + (fv1 - fv0) * t
            uu = fu + 0.05 * math.sin(vv * 9.0 + fu * 20.0)
            pts.append((cx + uu * half_w, top + vv * (bottom - top)))
        light = rng.random() < 0.45
        col = dorsal_light if light else INK
        c = tuple(int(vv) for vv in np.clip(col, 0, 255)) + (int(rng.uniform(16, 42)),)
        dr.line(pts, fill=c, width=int(rng.integers(2, 5)))
    # hair/cloak strands over the hood (back of head)
    for _ in range(75):
        fu = rng.uniform(-0.34, 0.34)
        fv0 = rng.uniform(0.0, 0.08)
        fv1 = fv0 + rng.uniform(0.10, 0.24)
        x0 = cx + fu * half_w
        pts = [(x0 + 3.5 * math.sin(t * 5.0 + fu * 30.0),
                top + (fv0 + (fv1 - fv0) * t) * (bottom - top))
               for t in np.linspace(0, 1, 7)]
        light = rng.random() < 0.38
        col = dorsal_light if light else INK
        c = tuple(int(vv) for vv in np.clip(col, 0, 255)) + (int(rng.uniform(26, 58)),)
        dr.line(pts, fill=c, width=int(rng.integers(2, 4)))
    ov = np.asarray(overlay).astype(np.float32)
    wgt = (ov[..., 3:4] / 255.0) * panel[..., None]
    rgb = rgb * (1 - wgt) + ov[..., :3] * wgt

    # ---- 6. warm rim just inside silhouette + ink contour + occlusion ------
    alpha_im = Image.fromarray(alpha.astype(np.uint8))
    eroded5 = erode_f(alpha_im, 5)
    eroded9 = erode_f(alpha_im, 9)
    rim_band = np.clip(eroded5 - eroded9, 0, 1)          # inner band
    rim_w = rim_band * (0.45 + 0.55 * np.clip(1 - v, 0, 1)) * (0.65 + 0.35 * boil)
    rgb = screen(rgb, rim_col, 0.70 * rim_w * mask)
    ink_band = np.clip(mask - erode_f(alpha_im, 3), 0, 1)  # outermost edge
    rgb = blend(rgb, INK, 0.52 * ink_band * (0.7 + 0.3 * boil))
    rgb = blend(rgb, INK, 0.22 * smoothstep(0.90, 1.0, v) * mask)  # ground occ.
    rgb = grain(rgb, alpha, rng, amount=7.0)
    return finish(rgb, orig, alpha)


def contact_sheets(bosses):
    os.makedirs(SHOTS, exist_ok=True)
    cols = [("orig idle", "{b}_idle_v04.png"), ("DOWN idle", "{b}_idle_down_v04.png"),
            ("UP idle", "{b}_idle_up_v04.png"), ("UP move_1", "{b}_move_1_up_v04.png"),
            ("UP move_2", "{b}_move_2_up_v04.png"), ("DOWN move_1", "{b}_move_1_down_v04.png")]
    cell, label_h = 200, 26
    paths = []
    for si in range(3):
        group = bosses[si * 6:(si + 1) * 6]
        sheet = Image.new("RGB", (len(cols) * cell, len(group) * (cell + label_h) + label_h), DUSK)
        dr = ImageDraw.Draw(sheet)
        for ci, (label, _) in enumerate(cols):
            dr.text((ci * cell + 8, 6), label, fill=(255, 214, 160))
        for ri, boss in enumerate(group):
            y0 = label_h + ri * (cell + label_h)
            dr.text((8, y0 + 4), boss.replace("btv_boss_", ""), fill=(255, 230, 200))
            for ci, (_, pat) in enumerate(cols):
                p = os.path.join(SPRITES, pat.format(b=boss))
                im = Image.open(p).convert("RGBA").resize((cell - 16, cell - 16), Image.LANCZOS)
                sheet.paste(im, (ci * cell + 8, y0 + label_h - 6), im)
        out = os.path.join(SHOTS, f"bosses-{si + 1}.jpg")
        sheet.save(out, quality=88)
        paths.append(out)
    return paths


def main():
    verify_only = "--verify-only" in sys.argv
    bosses, missing = discover()
    print(f"bosses with idle/move states: {len(bosses)}")
    for b in bosses:
        print(" ", b)
    if missing:
        print("MISSING STATES (reported, not invented):")
        for m in missing:
            print(" ", m)
    else:
        print("missing states: none")

    made = 0
    problems = []
    for boss in bosses:
        for state in STATES:
            src = os.path.join(SPRITES, f"{boss}_{state}_v04.png")
            if not os.path.exists(src):
                continue
            im = Image.open(src).convert("RGBA")
            src_alpha = np.asarray(im)[..., 3]
            for direction, fn in (("down", make_down), ("up", make_up)):
                dst = os.path.join(SPRITES, f"{boss}_{state}_{direction}_v04.png")
                if not verify_only:
                    fn(im, boss, state).save(dst)
                    made += 1
                # verify: exists, same canvas, alpha exact, not byte-identical
                if not os.path.exists(dst):
                    problems.append(f"{dst}: missing")
                    continue
                out = Image.open(dst).convert("RGBA")
                if out.size != im.size:
                    problems.append(f"{dst}: size {out.size} != {im.size}")
                if not np.array_equal(np.asarray(out)[..., 3], src_alpha):
                    problems.append(f"{dst}: alpha differs from original")
                with open(src, "rb") as f:
                    src_bytes = f.read()
                with open(dst, "rb") as f:
                    if f.read() == src_bytes:
                        problems.append(f"{dst}: byte-identical to original")
    total = len(bosses) * len(STATES) * 2
    print(f"variants written this run: {made} (expected total {total})")
    if problems:
        print("PROBLEMS:")
        for p in problems:
            print(" ", p)
        return 1
    print("verify: all variants present, same canvas, alpha exact, none byte-identical")
    if not verify_only:
        for p in contact_sheets(bosses):
            print("contact sheet:", p, os.path.getsize(p), "bytes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
