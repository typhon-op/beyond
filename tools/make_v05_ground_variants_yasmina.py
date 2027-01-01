#!/usr/bin/env python3
"""V05 valley ground repaint, REAL runtime tiles (Yasmina follow-up).

Why this exists: the first Yasmina pass repainted the 32px v01 tiles, but
the valley never displays those. `_td_tile_path()` in
game/scripts/systems/world_regions.gd hashes each ground position to a
128px v05 variant ("abcdefgh"[hash % 8]), so the tiles actually on
screen are:

  game/assets/sprites/btv_tile_scorched_ground_{a..h}_v05.png  (valley)
  game/assets/sprites/btv_tile_drowned_stone_{a..h}_v05.png    (path/ruins)

This tool repaints those 16 files in place, same names, same 128x128
size. No code edits, no commit/push.

Old read (measured): scorched = flat dark-brown mud, mean lum ~49 with a
narrow p10..p90 of ~44..54, variants near-identical; drowned = noisy
teal-green geometry, not basalt. New read per JINN-WORLD-GUIDE-REF.md:
perpetual dusk, ash + black sand, basalt plates/flagstones, copper dust,
ember breathing in cracks, cold blue-grey shadow against warm light,
worn path lighter than the ground around it. Dusk-readable: wider value
range and a slightly lifted mean, still dark enough that hero/props pop.

Method (PIL + numpy, deterministic seeds): paint at 512x512, downscale
LANCZOS to 128. Tileable value-noise fbm (wrapped grids), toroidal
Voronoi plates, black-sand wind ripples, soft brush dabs + elongated
wind strokes, basalt shards/pebbles with lit top edge and contact
shadow, ember flecks with halos.

Seamless-ish across ANY hash adjacency (not just self-tiling): every
variant blends to a shared family base field at its borders
(edge-fade mask), and feature overlays fade toward the border too, so
neighbouring tiles meet on identical edge values whichever letters the
hash picks. Variant character (ember-rich, ash-drift, black-sand,
shard field, copper-rich, cold pools, dense cracks, quiet rest tile)
lives in the interior.

All 8 variants per family are mean-luminance matched (scorched 57,
drowned path 63 -- path reads lighter/cooler against the valley) and
contrast-matched, so the hash mix does not read as a checkerboard.
In-game `_td_tint` adds only +-2% on top.

Originals backed up once to shots-v05/before/ (never overwritten on
rerun). Contact sheet: shots-v05/yasmina-variants-sheet.png
(before / after a..h + hash-mixed tiled field with path, game scale).

Rerunnable: python3 tools/make_v05_ground_variants_yasmina.py
"""
import math
import os
import random
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-v05")
BEFORE = os.path.join(SHOTS, "before")

SS = 512          # supersample canvas
FINAL = 128       # in-place size, unchanged
LETTERS = "abcdefgh"
FAMILIES = {
    "scorched_ground": {
        "target_lum": 57.0,
        "target_std": 13.5,
        # cold plum shadow -> black sand -> basalt -> copper ash -> pale ash
        "ramp": [(0.00, (24, 20, 29)), (0.28, (41, 35, 38)),
                 (0.50, (63, 53, 48)), (0.70, (88, 73, 60)),
                 (0.88, (114, 98, 81)), (1.00, (136, 118, 97))],
        "cold": (43, 47, 59),
        "crack_col": (16, 13, 17),
        "plate_n": 5, "crack_w": 5.6,
    },
    "drowned_stone": {
        "target_lum": 63.0,
        "target_std": 14.5,
        # cold basalt flagstone, ash-worn tops, copper dust in the wear
        "ramp": [(0.00, (29, 32, 40)), (0.30, (49, 52, 57)),
                 (0.54, (72, 73, 71)), (0.76, (97, 96, 88)),
                 (0.92, (122, 117, 101)), (1.00, (138, 130, 110))],
        "cold": (34, 42, 60),
        "crack_col": (15, 19, 26),
        "plate_n": 3, "crack_w": 7.2,
    },
}
EMBER = (255, 116, 36)
EMBER_HOT = (255, 198, 100)
COPPER = (150, 86, 45)
PATINA = (74, 104, 92)       # faint verdigris, drowned joints only

# Per-letter character. Same value structure, different interior life.
# ember: crack-glow strength, flecks: ember flecks, shards: basalt pieces,
# streak: wind-streak amount, cold: cold-pool amount, copper: dust amount,
# soot: dark pool amount, ash_dabs: extra pale drifts, plate_delta/crack_mul.
RECIPES = [
    dict(name="ember cracks", ember=1.00, flecks=6, shards=4, streak=0.16,
         cold=0.30, copper=0.7, soot=0.5, ash_dabs=0.8, plate_delta=0,
         crack_mul=1.0),
    dict(name="ash drift", ember=0.55, flecks=3, shards=3, streak=0.34,
         cold=0.24, copper=0.5, soot=0.3, ash_dabs=1.6, plate_delta=0,
         crack_mul=0.9),
    dict(name="black sand", ember=0.70, flecks=4, shards=2, streak=0.26,
         cold=0.28, copper=0.4, soot=1.1, ash_dabs=0.6, plate_delta=-1,
         crack_mul=0.8),
    dict(name="shard field", ember=0.60, flecks=3, shards=8, streak=0.14,
         cold=0.26, copper=0.6, soot=0.5, ash_dabs=0.8, plate_delta=0,
         crack_mul=1.0),
    dict(name="copper dust", ember=0.65, flecks=4, shards=4, streak=0.20,
         cold=0.22, copper=1.5, soot=0.4, ash_dabs=1.0, plate_delta=0,
         crack_mul=0.95),
    dict(name="cold pools", ember=0.45, flecks=2, shards=3, streak=0.18,
         cold=0.55, copper=0.4, soot=0.7, ash_dabs=0.7, plate_delta=0,
         crack_mul=1.0),
    dict(name="dense cracks", ember=0.85, flecks=5, shards=3, streak=0.12,
         cold=0.28, copper=0.6, soot=0.6, ash_dabs=0.6, plate_delta=1,
         crack_mul=0.85),
    dict(name="quiet rest", ember=0.35, flecks=2, shards=3, streak=0.22,
         cold=0.26, copper=0.5, soot=0.4, ash_dabs=1.1, plate_delta=-1,
         crack_mul=0.75),
]


# ------------------------------------------------------------------ noise

def value_noise(rng, nx, ny):
    """Tileable smooth value noise field, SSxSS float32 in [0,1]."""
    grid = np.array([[rng.random() for _ in range(nx)]
                     for _ in range(ny)], dtype=np.float64)
    xs = np.arange(SS) / SS * nx
    ys = np.arange(SS) / SS * ny
    xi, yi = np.floor(xs).astype(int), np.floor(ys).astype(int)
    xf, yf = xs - xi, ys - yi
    sx = xf * xf * (3 - 2 * xf)
    sy = yf * yf * (3 - 2 * yf)
    x0, x1 = xi % nx, (xi + 1) % nx
    y0, y1 = yi % ny, (yi + 1) % ny
    top = grid[np.ix_(y0, x0)] * (1 - sx) + grid[np.ix_(y0, x1)] * sx
    bot = grid[np.ix_(y1, x0)] * (1 - sx) + grid[np.ix_(y1, x1)] * sx
    return (top * (1 - sy[:, None]) + bot * sy[:, None]).astype(np.float32)


def fbm(rng, specs):
    total, wsum = None, 0.0
    for nx, ny, w in specs:
        f = value_noise(rng, nx, ny) * w
        total = f if total is None else total + f
        wsum += w
    return total / wsum


def smoothstep(a, b, x):
    f = np.clip((x - a) / (b - a), 0.0, 1.0)
    return f * f * (3 - 2 * f)


def edge_mask(fade=36.0):
    """0 at border -> 1 in interior. Variant detail lives behind this."""
    d = np.minimum(np.arange(SS), SS - 1 - np.arange(SS)).astype(np.float32)
    dist = np.minimum(d[None, :], d[:, None])
    return smoothstep(0.0, fade, dist)


EDGE = edge_mask()
EDGE_SOFT = 0.04 + 0.96 * EDGE     # overlays: faint at border, full inside


def ramp_image(stops, t):
    ts = np.array([s[0] for s in stops])
    img = np.empty(t.shape + (3,), dtype=np.float32)
    for k in range(3):
        img[..., k] = np.interp(t, ts, [s[1][k] for s in stops])
    return img


def blend(img, col, amount):
    """img (HxWx3 float) toward col by amount field (HxW)."""
    a = amount[..., None]
    return img * (1 - a) + np.array(col, dtype=np.float32) * a


def voronoi(rng, n, jitter=0.38):
    """Toroidal plate distances d1, d2 (tileable cracked plates)."""
    cell = SS / n
    pts = [((gx + 0.5 + rng.uniform(-jitter, jitter)) * cell,
            (gy + 0.5 + rng.uniform(-jitter, jitter)) * cell)
           for gy in range(n) for gx in range(n)]
    yy, xx = np.mgrid[0:SS, 0:SS].astype(np.float32)
    d1 = np.full((SS, SS), 1e18, dtype=np.float32)
    d2 = np.full((SS, SS), 1e18, dtype=np.float32)
    pid = np.zeros((SS, SS), dtype=np.int32)
    for i, (px, py) in enumerate(pts):
        dx = np.abs(xx - px); dx = np.minimum(dx, SS - dx)
        dy = np.abs(yy - py); dy = np.minimum(dy, SS - dy)
        d = dx * dx + dy * dy
        closer = d < d1
        d2 = np.where(closer, d1, np.minimum(d2, d))
        pid = np.where(closer, i, pid)
        d1 = np.where(closer, d, d1)
    return np.sqrt(d1), np.sqrt(d2), pid, len(pts)


# ----------------------------------------------------------------- fields

def make_fields(seed):
    """One set of tileable fields; shared set + one per variant."""
    rng = random.Random(seed)
    return {
        "drift": fbm(rng, [(3, 3, 1.0), (6, 6, 0.55), (12, 12, 0.28)]),
        "mottle": fbm(rng, [(8, 8, 1.0), (16, 16, 0.5), (32, 32, 0.22)]),
        # wind streaks: slow across x, fast down y -> horizontal drift
        "streak": fbm(rng, [(3, 14, 1.0), (6, 28, 0.45)]),
        "cold": fbm(rng, [(3, 3, 1.0), (6, 6, 0.5)]),
        "ember": fbm(rng, [(3, 3, 1.0), (6, 6, 0.5)]),
        "copper": fbm(rng, [(3, 3, 1.0), (7, 7, 0.5)]),
        "soot": fbm(rng, [(3, 3, 1.0), (6, 6, 0.5)]),
    }


def mix_field(shared, variant):
    """Shared at the border (seamless any-neighbour), variant inside."""
    return shared * (1 - EDGE) + variant * EDGE


# ---------------------------------------------------------------- painting

def paint_base(family, idx, shared, variant, recipe):
    cfg = FAMILIES[family]
    rng = random.Random(9100 + idx * 131 + (0 if family == "scorched_ground"
                                           else 47000))
    drift = mix_field(shared["drift"], variant["drift"])
    mottle = mix_field(shared["mottle"], variant["mottle"])
    streak = mix_field(shared["streak"], variant["streak"])
    cold_f = mix_field(shared["cold"], variant["cold"])
    ember_f = mix_field(shared["ember"], variant["ember"])
    copper_f = mix_field(shared["copper"], variant["copper"])
    soot_f = mix_field(shared["soot"], variant["soot"])

    fine = mix_field(shared["mottle"], variant["mottle"])
    # Recipe amounts blend to a family average at the border, so all
    # letters share (nearly) the same edge values; character is interior.
    def amt(key, avg):
        return avg + (recipe[key] - avg) * EDGE
    t = drift * 0.38 + mottle * 0.62
    t = t + (streak - 0.5) * amt("streak", 0.20)
    # granular ash/black-sand tooth (kept subtle: painterly, not pixelly)
    t = t + (fine - 0.5) * 0.10
    # black-sand wind ripples: integer wavevector = tileable, warped by
    # the (border-shared) drift so ripple lines continue across tiles.
    if family == "scorched_ground":
        yy, xx = np.mgrid[0:SS, 0:SS].astype(np.float32)
        phase = 2 * math.pi * (5 * xx / SS + 16 * yy / SS) \
            + (drift - 0.5) * 9.0
        ripple_mask = smoothstep(0.58, 0.34, t)   # only in dark sand
        t = t + np.sin(phase) * 0.030 * ripple_mask * (0.4 + 0.6 * EDGE)
    t = 0.5 + (t - 0.5) * 1.18                    # widen the value range
    # Mute value toward mid at the border: neighbours meet near the
    # family mean (soft seam) without an identical shared edge profile
    # repeating as periodic stripes across the field.
    t = 0.5 + (t - 0.5) * (0.55 + 0.45 * EDGE)
    img = ramp_image(cfg["ramp"], np.clip(t, 0, 1))

    # cold dusk shadow pools (drowned stone stays warmer: it is a path)
    cold_amt = amt("cold", 0.30) * (1.0 if family == "scorched_ground"
                                    else 0.62)
    img = blend(img, cfg["cold"],
                smoothstep(0.56, 0.24, cold_f) * cold_amt * 0.72
                * (0.35 + 0.65 * EDGE))
    # copper dust settling where its field is high
    img = blend(img, COPPER,
                smoothstep(0.60, 0.86, copper_f) * 0.26 * amt("copper", 0.7)
                * EDGE_SOFT)
    # soot / scorch pools
    img = blend(img, (14, 11, 15),
                smoothstep(0.62, 0.88, soot_f) * 0.34 * amt("soot", 0.55)
                * EDGE_SOFT)

    # plates: per-plate tone, gentle dome, broken dark joints with
    # ember/patina/ash in them. Crack width/strength vary along their
    # length (noise-broken) so they read as cracked earth, not glaze.
    plate_n = max(2, cfg["plate_n"] + recipe["plate_delta"])
    d1, d2, pid, npts = voronoi(rng, plate_n)
    edge_dist = d2 - d1
    crack_w = cfg["crack_w"] * recipe["crack_mul"]
    plate_tone = np.array([rng.uniform(0.90, 1.09) for _ in range(npts)],
                          dtype=np.float32)[pid]
    plate_tone = 1.0 + (plate_tone - 1.0) * (0.12 + 0.88 * EDGE)
    dome = 1.0 + (0.055 * smoothstep(SS / plate_n * 0.55, 0.0, d1) - 0.02) \
        * (0.3 + 0.7 * EDGE)
    img = img * (dome * plate_tone)[..., None]
    wobble = (mottle - 0.5) * crack_w * 1.5
    crack = smoothstep(crack_w, crack_w * 0.18, edge_dist + wobble) \
        * (0.45 + 0.55 * smoothstep(0.30, 0.72, fine)) \
        * (0.05 + 0.95 * EDGE)
    # secondary hairline cracks inside plates
    hd1, hd2, _, _ = voronoi(rng, plate_n * 2)
    hair = smoothstep(2.8, 0.6, (hd2 - hd1) + (fine - 0.5) * 3.0) \
        * smoothstep(0.42, 0.75, mottle) * 0.34 * EDGE
    img = blend(img, cfg["crack_col"], hair)
    if family == "scorched_ground":
        glow = smoothstep(0.66, 0.86, ember_f) * amt("ember", 0.65)
        crack_col = np.empty_like(img)
        for k in range(3):
            crack_col[..., k] = cfg["crack_col"][k] \
                + EMBER[k] * (0.42, 0.30, 0.18)[k] * glow
        img = img * (1 - (crack * 0.78)[..., None]) \
            + crack_col * (crack * 0.78)[..., None]
        # warm spill just outside glowing cracks
        spill = smoothstep(crack_w * 3.4, crack_w, edge_dist) * glow
        img[..., 0] += EMBER[0] * 0.07 * spill
        img[..., 1] += EMBER[1] * 0.045 * spill
    else:
        # drowned basalt: dark damp joint, faint patina, ash settled
        # in a pale band beside the joint (worn path read)
        patina = smoothstep(0.60, 0.85, copper_f) * 0.35
        crack_col = np.empty_like(img)
        for k in range(3):
            crack_col[..., k] = cfg["crack_col"][k] * (1 - patina) \
                + PATINA[k] * patina
        img = img * (1 - (crack * 0.80)[..., None]) \
            + crack_col * (crack * 0.80)[..., None]
        band = smoothstep(crack_w * 2.6, crack_w * 1.15, edge_dist) \
            * (1 - smoothstep(crack_w * 1.15, crack_w * 0.4, edge_dist))
        img = blend(img, (150, 138, 118),
                    band * 0.20 * (0.3 + 0.7 * EDGE))
        # rare ember breathing in one joint stretch, path is not lava
        glow = smoothstep(0.80, 0.93, ember_f) * amt("ember", 0.65)
        img[..., 0] += EMBER[0] * 0.16 * glow * crack
        img[..., 1] += EMBER[1] * 0.10 * glow * crack
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB")


def wrapped(draw_fn):
    for oy in (-SS, 0, SS):
        for ox in (-SS, 0, SS):
            draw_fn(ox, oy)


def apply_overlay(img, overlay, fade):
    """Composite RGBA overlay with its alpha scaled by a fade field."""
    arr = np.array(overlay).astype(np.float32)
    arr[..., 3] *= fade
    overlay = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def brushwork(img, seed, recipe, family):
    """Soft dabs + elongated wind strokes: the painterly layer."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    ash_w = 0.42 * recipe["ash_dabs"]
    for _ in range(110):
        kind = rng.random()
        if kind < ash_w / (ash_w + 0.58):
            col = (146, 130, 110)        # pale ash drift
        elif kind < 0.68:
            col = (142, 86, 48)          # copper dust
        elif kind < 0.86:
            col = (54, 62, 84)           # cold dusk shadow
        else:
            col = (15, 12, 17)           # soot pool
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        rx = rng.uniform(36, 110)
        ry = rx * rng.uniform(0.24, 0.48)
        alpha = rng.randint(9, 24)
        wrapped(lambda ox, oy, cx=cx, cy=cy, rx=rx, ry=ry, col=col,
                alpha=alpha:
                d.ellipse([cx - rx + ox, cy - ry + oy,
                           cx + rx + ox, cy + ry + oy],
                          fill=col + (alpha,)))
    # wind strokes: tapered-feeling short lines along the drift direction
    for _ in range(210):
        cx = rng.uniform(30, SS - 30)
        cy = rng.uniform(30, SS - 30)
        ang = math.radians(rng.uniform(-26, -6))   # prevailing wind
        length = rng.uniform(26, 96)
        dx, dy = math.cos(ang) * length / 2, math.sin(ang) * length / 2
        kind = rng.random()
        if family == "scorched_ground":
            col = ((168, 150, 124) if kind < 0.45 else
                   (154, 96, 54) if kind < 0.68 else
                   (30, 25, 30) if kind < 0.88 else (70, 78, 98))
        else:
            col = ((162, 154, 136) if kind < 0.42 else
                   (140, 92, 56) if kind < 0.60 else
                   (26, 30, 38) if kind < 0.85 else (84, 104, 96))
        alpha = rng.randint(10, 30)
        width = rng.randint(3, 9)
        wrapped(lambda ox, oy, cx=cx, cy=cy, dx=dx, dy=dy, col=col,
                alpha=alpha, width=width:
                d.line([cx - dx + ox, cy - dy + oy,
                        cx + dx + ox, cy + dy + oy],
                       fill=col + (alpha,), width=width))
    # stippled grain clusters: ash tooth / black-sand grit / copper specks
    for _ in range(900):
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        r = rng.uniform(1.6, 4.6)
        kind = rng.random()
        col = ((176, 158, 130) if kind < 0.38 else
               (24, 20, 24) if kind < 0.72 else
               (168, 104, 58) if kind < 0.88 else (96, 106, 128))
        alpha = rng.randint(14, 42)
        wrapped(lambda ox, oy, cx=cx, cy=cy, r=r, col=col, alpha=alpha:
                d.ellipse([cx - r + ox, cy - r * 0.7 + oy,
                           cx + r + ox, cy + r * 0.7 + oy],
                          fill=col + (alpha,)))
    overlay = overlay.filter(ImageFilter.GaussianBlur(2.6))
    return apply_overlay(img, overlay, EDGE_SOFT)


def shards(img, seed, count, family):
    """Angular basalt shards/pebbles, lit top edge, contact shadow.
    Centres kept off the border so no piece is cut by a seam."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(count):
        cx = rng.uniform(58, SS - 58)
        cy = rng.uniform(58, SS - 58)
        r = rng.uniform(13, 30) if family == "scorched_ground" \
            else rng.uniform(10, 22)
        n = rng.randint(5, 7)
        ang0 = rng.uniform(0, math.tau)
        poly = []
        for i in range(n):
            a = ang0 + i * math.tau / n + rng.uniform(-0.25, 0.25)
            rr = r * rng.uniform(0.62, 1.05)
            poly.append((cx + math.cos(a) * rr,
                         cy + math.sin(a) * rr * 0.76))
        tone = rng.randint(72, 104)
        fill = (tone, tone - 7, tone - 14, 238) \
            if family == "scorched_ground" else (tone - 6, tone - 2, tone, 238)
        d.ellipse([cx - r, cy - r * 0.48 + 7, cx + r, cy + r * 0.60 + 7],
                  fill=(7, 5, 9, 118))                       # contact shadow
        d.polygon(poly, fill=fill)
        top = sorted(sorted(poly, key=lambda p: p[1])[:3],
                     key=lambda p: p[0])                      # lit top edge
        d.line(top, fill=(205, 172, 130, 118), width=5)
        d.ellipse([cx - r * 0.42, cy - r * 0.44, cx + r * 0.26,
                   cy - r * 0.04], fill=(238, 222, 196, 48))  # ash sheen
        # copper glint on some shards
        if rng.random() < 0.45:
            gx, gy = cx + rng.uniform(-r, r) * 0.5, cy - r * 0.2
            d.ellipse([gx - 4, gy - 2.5, gx + 4, gy + 2.5],
                      fill=(214, 128, 66, 130))
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.6))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def ember_flecks(img, seed, count):
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(count):
        cx = rng.uniform(52, SS - 52)
        cy = rng.uniform(52, SS - 52)
        r = rng.uniform(2.8, 4.8)
        d.ellipse([cx - r * 3.6, cy - r * 3.6, cx + r * 3.6, cy + r * 3.6],
                  fill=EMBER + (34,))                          # halo
        d.ellipse([cx - r, cy - r, cx + r, cy + r],
                  fill=EMBER + (228,))                         # body
        d.ellipse([cx - r * 0.42, cy - r * 0.42, cx + r * 0.42,
                   cy + r * 0.42], fill=EMBER_HOT + (255,))    # hot core
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.4))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def finish(img, family):
    """Downscale to 128, match contrast + mean luminance to family."""
    cfg = FAMILIES[family]
    small = img.resize((FINAL, FINAL), Image.LANCZOS)
    small = small.filter(ImageFilter.UnsharpMask(radius=1.2, percent=38,
                                                 threshold=2))
    arr = np.array(small).astype(np.float64)
    w = np.array([0.2126, 0.7152, 0.0722])
    # Adjustments fade out at the border so matching luminance/contrast
    # does not shift each letter's edge values apart (seam control);
    # the interior compensates slightly instead.
    d = np.minimum(np.arange(FINAL), FINAL - 1 - np.arange(FINAL))
    mask = smoothstep(0.0, 9.0,
                      np.minimum(d[None, :], d[:, None]).astype(np.float32))
    mask = (0.08 + 0.92 * mask)[..., None].astype(np.float64)
    for _ in range(4):          # contrast + exact mean-lum, iterated
        lum = np.clip(arr, 0, 255) @ w
        k = float(np.clip(cfg["target_std"] / max(lum.std(), 1e-6),
                          0.80, 1.40))
        mean = arr.mean(axis=(0, 1))
        arr = mean + (arr - mean) * (1.0 + (k - 1.0) * mask)
        lum = np.clip(arr, 0, 255) @ w
        f = cfg["target_lum"] / lum.mean()
        arr = arr * (1.0 + (f - 1.0) * mask)
    return Image.fromarray(np.clip(np.round(arr), 0, 255).astype(np.uint8),
                           "RGB")


def make_family(family):
    base_seed = 6100 if family == "scorched_ground" else 6200
    shared = make_fields(base_seed)
    tiles = {}
    for idx, letter in enumerate(LETTERS):
        recipe = RECIPES[idx]
        variant = make_fields(base_seed + 100 + idx * 17)
        img = paint_base(family, idx, shared, variant, recipe)
        img = brushwork(img, base_seed + 300 + idx * 17, recipe, family)
        img = shards(img, base_seed + 500 + idx * 17, recipe["shards"],
                     family)
        flecks = max(1, recipe["flecks"] - 1) if family == "scorched_ground" \
            else max(0, recipe["flecks"] - 3)
        img = ember_flecks(img, base_seed + 700 + idx * 17, flecks)
        name = f"btv_tile_{family}_{letter}_v05.png"
        tiles[name] = finish(img, family)
    return tiles


# ----------------------------------------------------------- contact sheet

def load_font(size):
    for path in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def td_hash_letter(tx, ty):
    """Mirror of _td_hash() in world_regions.gd (64px tile coords)."""
    h = tx * 374761393 + ty * 668265263
    h = (h ^ (h >> 13)) * 1274126177
    h &= (1 << 64) - 1
    if h >= (1 << 63):
        h -= 1 << 64
    return LETTERS[abs(h ^ (h >> 16)) % 8]


def contact_sheet(all_tiles):
    pad, head, cell = 14, 32, 176
    W = pad + 8 * (cell + pad)
    field_h = 64 * 7
    H = pad + 4 * (head + cell + pad) + head + field_h + pad
    sheet = Image.new("RGB", (W, H), (18, 16, 22))
    d = ImageDraw.Draw(sheet)
    font, small = load_font(20), load_font(15)

    def row(y, title, imgs, labels):
        d.text((pad, y), title, fill=(232, 214, 180), font=font)
        y += head
        for i, (im, lab) in enumerate(zip(imgs, labels)):
            x = pad + i * (cell + pad)
            sheet.paste(im.convert("RGB").resize((cell, cell),
                                                 Image.BILINEAR), (x, y))
            d.rectangle([x, y, x + cell - 1, y + cell - 1],
                        outline=(90, 80, 70))
            d.text((x + 5, y + cell - 21), lab, fill=(255, 240, 214),
                   font=small)
        return y + cell + pad

    for family in FAMILIES:
        names = [f"btv_tile_{family}_{c}_v05.png" for c in LETTERS]
        before = [Image.open(os.path.join(BEFORE, n)) for n in names]
        after = [all_tiles[n] for n in names]
        labels = [f"{c} {RECIPES[i]['name']}" for i, c in enumerate(LETTERS)]
        y = row(pad if family == "scorched_ground" else y,
                f"BEFORE {family} a-h (128px, shown {cell}px)",
                before, list(LETTERS))
        y = row(y, f"AFTER {family} a-h  Yasmina V05 variants",
                after, labels)

    # Hash-mixed field at game scale: 128px tile shown at 64px, valley
    # ground with a 2-row drowned-stone path, letters from the real hash.
    d.text((pad, y), "TILED FIELD  hash-mixed valley + drowned path "
           "(game scale, 64px/tile)", fill=(232, 214, 180), font=font)
    y += head
    field = Image.new("RGB", (W - 2 * pad, field_h), (0, 0, 0))
    cache = {}
    for ty in range(field_h // 64):
        for tx in range(field.width // 64):
            family = "drowned_stone" if ty in (3, 4) else "scorched_ground"
            name = f"btv_tile_{family}_{td_hash_letter(tx, ty)}_v05.png"
            if name not in cache:
                cache[name] = all_tiles[name].resize((64, 64),
                                                     Image.BILINEAR)
            field.paste(cache[name], (tx * 64, ty * 64))
    sheet.paste(field, (pad, y))
    d.rectangle([pad, y, pad + field.width - 1, y + field_h - 1],
                outline=(90, 80, 70))
    out = os.path.join(SHOTS, "yasmina-variants-sheet.png")
    sheet.save(out)
    return out


def stats(img):
    arr = np.array(img.convert("RGB")).astype(np.float64)
    lum = arr @ np.array([0.2126, 0.7152, 0.0722])
    return (tuple(round(float(v), 1) for v in arr.mean(axis=(0, 1))),
            round(float(lum.mean()), 2), round(float(lum.std()), 1),
            round(float(np.percentile(lum, 10)), 1),
            round(float(np.percentile(lum, 90)), 1))


def seam_check(all_tiles):
    """Mean abs edge difference: worst adjacent-letter pairing per family.
    Lower = more seamless across hash neighbours."""
    for family in FAMILIES:
        imgs = {c: np.array(all_tiles[f"btv_tile_{family}_{c}_v05.png"])
                .astype(np.float64) for c in LETTERS}
        worst = 0.0
        for a in LETTERS:
            for b in LETTERS:
                worst = max(worst,
                            np.abs(imgs[a][:, -1] - imgs[b][:, 0]).mean(),
                            np.abs(imgs[a][-1, :] - imgs[b][0, :]).mean())
        print(f"seam {family}: worst adjacent-letter edge diff "
              f"{worst:.2f} (0=perfect)")


def main():
    os.makedirs(BEFORE, exist_ok=True)
    names = [f"btv_tile_{fam}_{c}_v05.png"
             for fam in FAMILIES for c in LETTERS]
    for name in names:
        src, dst = os.path.join(SPRITES, name), os.path.join(BEFORE, name)
        if not os.path.exists(dst):        # keep the true original forever
            shutil.copy2(src, dst)
            print("backup:", dst)
        else:
            print("backup exists, kept:", dst)

    all_tiles = {}
    for family in FAMILIES:
        all_tiles.update(make_family(family))
    for name in names:
        img = all_tiles[name]
        assert img.size == (FINAL, FINAL), (name, img.size)
        img.save(os.path.join(SPRITES, name))
        mean, lum, std, p10, p90 = stats(img)
        print(f"wrote {name} {img.size} meanRGB={mean} lum={lum} "
              f"std={std} p10={p10} p90={p90}")
    seam_check(all_tiles)
    print("sheet:", contact_sheet(all_tiles))


if __name__ == "__main__":
    main()
