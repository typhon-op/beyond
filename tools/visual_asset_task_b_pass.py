#!/usr/bin/env python3
"""Visual Asset Task B (2026-12-29): technical polish, existing Jinn palette.
No redesign / no new identity / no code edits. In-place asset pass:
- 3 existing merchant-stall variants (v01/v04/v05) weathered distinctly,
  canopy fold shade, goods-cluster seams/AO, grime streaks, contact shadow.
- Crates/barrels/signpost: directional 3/4 shading, grain, edge bevel, AO.
- Terrain v05 tiles: wrap-periodic repetition-breaking mottle, mean
  luminance preserved per tile, wrap-edge blend re-asserted (seamless).
  Detail decals / hub wash / worn path / light pool: alpha softened.
- Rocks/nodes/vegetation/trees: weathered 3/4 shaping (top-left light,
  base AO, rim light, mean-neutral speckle), soft baked contact shadow.
- Torch/brazier/lantern/blue-flame sprites: highlight softening + faint
  halo glow in transparent space; flame identity/colors kept.
Deterministic (seeded by filename). Run once; backup taken by caller.
"""
import glob, hashlib, os
import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")
CHANGED = []

def seed_of(name):
    return int(hashlib.md5(name.encode()).hexdigest()[:8], 16)

def load(name):
    p = os.path.join(ROOT, name)
    return p, np.asarray(Image.open(p).convert("RGBA")).astype(np.float32)

def save(p, arr):
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA").save(p)
    CHANGED.append(os.path.basename(p))

def lum(arr):
    return 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]

def mean_lum(arr):
    m = arr[..., 3] > 200
    return float(lum(arr)[m].mean()) if m.any() else 0.0

def preserve_mean(arr, target):
    cur = mean_lum(arr)
    if cur > 1 and target > 1:
        f = float(np.clip(target / cur, 0.9, 1.1))
        arr[..., :3] *= f
    return arr

def desaturate(arr, strength, sat_dependent=True):
    """Pull toward luminance; strongest on candy-saturated pixels."""
    l = lum(arr)[..., None]
    if sat_dependent:
        mx = arr[..., :3].max(-1); mn = arr[..., :3].min(-1)
        sat = np.where(mx > 1, (mx - mn) / np.maximum(mx, 1), 0)
        k = (strength * np.clip(sat * 1.6, 0, 1))[..., None]
    else:
        k = strength
    arr[..., :3] = arr[..., :3] * (1 - k) + l * k
    return arr

def grids(h, w):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    return xx / max(w - 1, 1), yy / max(h - 1, 1)

def shade_field(arr, top=0.06, bottom=-0.10, left=0.03, right=-0.04):
    """3/4 directional shading, mean-luminance preserved."""
    h, w = arr.shape[:2]; xn, yn = grids(h, w)
    target = mean_lum(arr)
    f = 1.0 + top * (1 - yn) + bottom * yn + left * (1 - xn) + right * xn
    # centre the field so it shapes rather than re-grades
    f = f - (f.mean() - 1.0)
    arr[..., :3] *= f[..., None]
    return preserve_mean(arr, target)

def value_noise(h, w, seed, cell, periodic=False):
    rng = np.random.default_rng(seed)
    gh, gw = max(2, h // cell + 2), max(2, w // cell + 2)
    g = rng.random((gh, gw)).astype(np.float32)
    if periodic:
        g[-1, :] = g[0, :]; g[:, -1] = g[:, 0]
    im = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    n = np.asarray(im).astype(np.float32) / 255.0
    return n - n.mean()  # mean-neutral

def weather(arr, seed, amp=0.05, cell=9, streak=0.0):
    """Mean-neutral mottling + optional vertical grime streaks."""
    h, w = arr.shape[:2]; target = mean_lum(arr)
    n = value_noise(h, w, seed, cell) + 0.5 * value_noise(h, w, seed + 7, max(3, cell // 3))
    f = 1.0 + amp * n
    if streak > 0:
        rng = np.random.default_rng(seed + 13)
        cols = rng.random(w).astype(np.float32)
        cols = np.convolve(np.pad(cols, 4, mode="edge"), np.ones(9) / 9, "valid")[:w]
        _, yn = grids(h, w)
        f = f * (1.0 - streak * (cols[None, :] - cols.mean()) * (1 - yn * 0.5))
    arr[..., :3] *= f[..., None]
    return preserve_mean(arr, target)

def edge_rim(arr, light=0.10, dark=0.12):
    """Lighten top/left silhouette edge, darken bottom/right (3/4 read)."""
    a = arr[..., 3] > 128
    up = np.zeros_like(a); up[1:, :] = a[:-1, :]
    left = np.zeros_like(a); left[:, 1:] = a[:, :-1]
    down = np.zeros_like(a); down[:-1, :] = a[1:, :]
    right = np.zeros_like(a); right[:, :-1] = a[:, 1:]
    hi = a & (~up | ~left); lo = a & (~down | ~right)
    arr[..., :3][hi] *= (1 + light)
    arr[..., :3][lo] *= (1 - dark)
    return arr

def composite_under(arr, color, alpha_map):
    """Composite a soft layer (shadow/glow) UNDER existing pixels."""
    sa = np.clip(alpha_map, 0, 255) / 255.0
    a = arr[..., 3] / 255.0
    out_a = a + sa * (1 - a)
    for c in range(3):
        arr[..., c] = np.where(out_a > 0.001,
            (arr[..., c] * a + color[c] * sa * (1 - a)) / np.maximum(out_a, 0.001), 0)
    arr[..., 3] = out_a * 255
    return arr

def contact_shadow(arr, alpha_max=42, ry_frac=0.055):
    """Soft baked ellipse at sprite base (transparent corners only)."""
    h, w = arr.shape[:2]
    ys, xs = np.where(arr[..., 3] > 40)
    if len(xs) == 0:
        return arr
    cx = (xs.min() + xs.max()) / 2; rx = max((xs.max() - xs.min()) / 2 * 0.94, 4)
    by = ys.max(); ry = max(h * ry_frac, 2.0)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    d = ((xx - cx) / rx) ** 2 + ((yy - (by - ry * 0.35)) / ry) ** 2
    amap = alpha_max * np.clip(1 - d, 0, 1) ** 1.5
    return composite_under(arr, (8, 6, 5), amap)

def base_ao(arr, depth=0.16, frac=0.22):
    h, w = arr.shape[:2]; _, yn = grids(h, w)
    t = np.clip((yn - (1 - frac)) / frac, 0, 1)
    arr[..., :3] *= (1 - depth * t * t)[..., None]
    return arr

# ---------------------------------------------------------------- stalls
def stall(name, desat, streak):
    p, arr = load(name); h, w = arr.shape[:2]
    xn, yn = grids(h, w); target = mean_lum(arr)
    arr = desaturate(arr, desat)
    # canopy fold shading (top ~45%): soft vertical folds
    fold = 1.0 + 0.055 * np.sin(xn * np.pi * 16) * np.clip(1 - yn / 0.45, 0, 1)
    # goods band (~45-68%): cluster seams every ~1/6 width + under-shelf AO
    seam = 1.0 - 0.10 * np.exp(-((np.abs((xn * 6) % 1 - 0.5) - 0.5) * 14) ** 2) \
        * np.clip(1 - np.abs(yn - 0.56) / 0.13, 0, 1)
    arr[..., :3] *= (fold * seam)[..., None]
    arr = weather(arr, seed_of(name), amp=0.045, cell=max(4, w // 28), streak=streak)
    arr = shade_field(arr, top=0.04, bottom=-0.07, left=0.02, right=-0.03)
    arr = base_ao(arr, 0.14, 0.18)
    arr = preserve_mean(arr, target * 0.985)  # weathered = a touch duller
    arr = contact_shadow(arr, 46)
    save(p, arr)

stall("btv_prop_merchant_stall_v01.png", desat=0.55, streak=0.10)
stall("btv_prop_merchant_stall_v04.png", desat=0.75, streak=0.14)  # candy -> Jinn
stall("btv_prop_merchant_stall_v05.png", desat=0.22, streak=0.08)  # already muted

# ------------------------------------------------------- crates/barrels/sign
def wood_prop(name, grain_amp=0.05):
    p, arr = load(name); h, w = arr.shape[:2]; seed = seed_of(name)
    arr = desaturate(arr, 0.18)
    arr = shade_field(arr, top=0.07, bottom=-0.11, left=0.035, right=-0.045)
    # horizontal grain lines, mean-neutral
    rng = np.random.default_rng(seed)
    rows = rng.random(h).astype(np.float32)
    rows = np.convolve(np.pad(rows, 2, mode="edge"), np.ones(5) / 5, "valid")[:h]
    arr[..., :3] *= (1 + grain_amp * (rows - rows.mean()) * 2)[:, None, None]
    arr = weather(arr, seed, amp=0.04, cell=max(4, w // 18))
    arr = edge_rim(arr, 0.09, 0.13)
    arr = base_ao(arr, 0.16, 0.20)
    arr = contact_shadow(arr, 44)
    save(p, arr)

wood_prop("btv_prop_crates_v05.png")
wood_prop("btv_prop_barrels_v05.png")
wood_prop("btv_mx_prop_signpost_v01.png", grain_amp=0.07)  # tiny: pixel-safe

# ------------------------------------------------------------------ terrain
def wrap_blend(arr, band=6):
    out = arr.copy()
    for i in range(band):
        t = 0.5 * (1 - i / band)
        a, b = arr[:, i].copy(), arr[:, -1 - i].copy()
        out[:, i, :3] = a[:, :3] * (1 - t) + b[:, :3] * t
        out[:, -1 - i, :3] = b[:, :3] * (1 - t) + a[:, :3] * t
    arr2 = out.copy()
    for i in range(band):
        t = 0.5 * (1 - i / band)
        a, b = arr2[i].copy(), arr2[-1 - i].copy()
        out[i, :, :3] = a[:, :3] * (1 - t) + b[:, :3] * t
        out[-1 - i, :, :3] = b[:, :3] * (1 - t) + a[:, :3] * t
    return out

tile_paths = [p for p in sorted(glob.glob(os.path.join(ROOT, "btv_tile_*_v05.png")))
              if "_detail_" not in p and "_wash_" not in p]
for p in tile_paths:
    name = os.path.basename(p)
    arr = np.asarray(Image.open(p).convert("RGBA")).astype(np.float32)
    h, w = arr.shape[:2]; target = mean_lum(arr)
    # wrap-periodic low-frequency mottle breaks repetition, keeps identity
    n = value_noise(h, w, seed_of(name), 32, periodic=True) \
        + 0.6 * value_noise(h, w, seed_of(name) + 3, 16, periodic=True)
    arr[..., :3] *= (1 + 0.055 * n)[..., None]
    arr = wrap_blend(arr, band=6)
    arr = preserve_mean(arr, target)  # luminance preserved per tile
    save(p, arr)

# detail decals + wash + path + light pool: soften alpha, quiet colour
for p in sorted(glob.glob(os.path.join(ROOT, "btv_tile_detail_*_v05.png"))):
    name = os.path.basename(p)
    im = Image.open(p).convert("RGBA")
    arr = desaturate(np.asarray(im).astype(np.float32), 0.15)
    a = Image.fromarray(arr[..., 3].astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.9))
    amax = arr[..., 3].max()
    arr[..., 3] = np.asarray(a).astype(np.float32)
    if arr[..., 3].max() > 0:
        arr[..., 3] *= amax / arr[..., 3].max()  # never stronger than before
    save(p, arr)

for name, blur in [("btv_tile_hub_wash_v05.png", 2.0),
                   ("btv_fx_light_pool_v05.png", 3.0),
                   ("btv_fx_worn_path_v05.png", 1.6)]:
    p, arr = load(name)
    a = Image.fromarray(arr[..., 3].astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur))
    amax = arr[..., 3].max(); arr[..., 3] = np.asarray(a).astype(np.float32)
    if arr[..., 3].max() > 0:
        arr[..., 3] *= amax / arr[..., 3].max()
    if "worn_path" in name:  # taper ribbon edges (top/bottom)
        _, yn = grids(*arr.shape[:2])
        arr[..., 3] *= np.clip(np.maximum(np.sin(np.pi * np.clip(yn, 0, 1)), 0) ** 0.7, 0, 1)
    save(p, arr)

# ------------------------------------------- rocks / nodes / vegetation / trees
veg = ["veg_rock", "veg_bush", "veg_grass_a", "veg_grass_b", "veg_flowers", "veg_moss"]
for kind in veg:
    name = f"btv_prop_{kind}_v05.png"; p, arr = load(name)
    arr = desaturate(arr, 0.14)
    arr = shade_field(arr, top=0.09, bottom=-0.13, left=0.04, right=-0.05)
    arr = weather(arr, seed_of(name), amp=0.06, cell=10)
    arr = edge_rim(arr, 0.10, 0.12)
    arr = base_ao(arr, 0.18, 0.24)
    if kind in ("veg_rock", "veg_bush"):
        arr = contact_shadow(arr, 40)
    save(p, arr)

nodes_trees = [
    "iron_node_v01", "iron_node_rich_v01", "frost_iron_node_v01",
    "salted_copper_node_v01", "sandglass_node_v01", "storm_ore_node_v01",
    "void_node_v01", "salt_deposit_v01", "ash_pile_v01", "ice_crystal_v01",
    "ash_tree_v01", "darkwood_tree_v01", "frost_pine_v01", "desert_palm_v01",
    "reed_clump_v01", "poison_herb_v01", "tree_eternal_ash_v01",
]
for kind in nodes_trees:
    name = f"btv_prop_{kind}.png"
    if not os.path.exists(os.path.join(ROOT, name)):
        continue
    p, arr = load(name)
    # tiny pixel sprites: gradient/speckle only, alpha silhouette untouched
    arr = desaturate(arr, 0.16)
    arr = shade_field(arr, top=0.08, bottom=-0.12, left=0.04, right=-0.05)
    arr = weather(arr, seed_of(name), amp=0.055, cell=5)
    arr = edge_rim(arr, 0.08, 0.10)
    arr = base_ao(arr, 0.15, 0.20)
    arr = contact_shadow(arr, 34, ry_frac=0.09)
    save(p, arr)

# ------------------------------------------------------ flames / lantern soften
def soften_flame(name, glow_alpha=34, glow_radius=3.0):
    p, arr = load(name); h, w = arr.shape[:2]
    l = lum(arr); mx = arr[..., :3].max(-1); mn = arr[..., :3].min(-1)
    sat = np.where(mx > 1, (mx - mn) / np.maximum(mx, 1), 0)
    flame = (arr[..., 3] > 60) & (l > 90) & (sat > 0.25)
    if flame.sum() < 8:  # fall back: brightest region
        flame = (arr[..., 3] > 60) & (l > np.percentile(l[arr[..., 3] > 60], 85))
    # blend flame pixels toward a blurred copy: hard core -> soft gradient
    blurred = np.asarray(Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
                         .filter(ImageFilter.GaussianBlur(1.1))).astype(np.float32)
    m = flame[..., None].astype(np.float32) * 0.55
    arr[..., :3] = arr[..., :3] * (1 - m) + blurred[..., :3] * m
    arr = desaturate(arr, 0.10)  # white-hot core calmed, hue kept
    # faint halo in transparent space, coloured by mean flame colour
    if flame.any():
        color = arr[..., :3][flame].mean(axis=0)
        mask = Image.fromarray((flame * 255).astype(np.uint8)) \
            .filter(ImageFilter.GaussianBlur(glow_radius))
        amap = np.asarray(mask).astype(np.float32) / 255.0 * glow_alpha
        arr = composite_under(arr, tuple(float(c) for c in color), amap)
    save(p, arr)

for n in ["btv_prop_blue_flame_anim_1_v01.png", "btv_prop_blue_flame_anim_2_v01.png",
          "btv_prop_blue_flame_anim_3_v01.png", "btv_prop_blue_flame_anim_4_v01.png",
          "btv_prop_blue_flame_brazier_v01.png", "btv_prop_flame_shrine_v01.png",
          "btv_prop_brazier_light_v01.png"]:
    soften_flame(n, glow_alpha=32, glow_radius=2.6)
soften_flame("btv_prop_brazier_v05.png", glow_alpha=30, glow_radius=6.0)
soften_flame("btv_prop_lantern_post_v05.png", glow_alpha=28, glow_radius=5.0)

print(f"Task B pass done. Files changed: {len(CHANGED)}")
for n in CHANGED:
    print(" ", n)
