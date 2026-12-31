#!/usr/bin/env python3
"""Visual polish pass (2026-12-29): fix source assets, not overlays.
- Ground tiles v05: per-biome luminance normalization (kills checkerboard
  bright/dark squares), contrast compression, desaturation, wrap-edge blend
  (seamless tiling, no hard seams).
- Detail overlays: alpha + saturation reduced (sparkle/noise clutter).
- Stall/fence/crates/barrels/lantern/houses: unified warm muted grade so
  props share one palette/perspective family.
Original art only; same files, same designs, graded in place.
"""
import glob, os, re, statistics
from PIL import Image, ImageEnhance

ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")

def lum(px):
    vals = [0.299*r+0.587*g+0.114*b for r, g, b, a in px if a > 200]
    return statistics.mean(vals) if vals else 0.0

def grade(im, bright=1.0, contrast=0.86, sat=0.88):
    rgb = im.convert("RGB")
    rgb = ImageEnhance.Brightness(rgb).enhance(bright)
    rgb = ImageEnhance.Contrast(rgb).enhance(contrast)
    rgb = ImageEnhance.Color(rgb).enhance(sat)
    out = rgb.convert("RGBA"); out.putalpha(im.getchannel("A"))
    return out

def wrap_blend(im, band=14):
    """Blend opposite edges so tiles repeat without visible seams."""
    w, h = im.size; px = im.load(); src = im.copy(); sp = src.load()
    for y in range(h):
        for i in range(band):
            t = 0.5 * (1 - i / band)
            for xa, xb in ((i, w-1-i),):
                a, b = sp[xa, y], sp[xb, y]
                px[xa, y] = tuple(int(a[c]*(1-t)+b[c]*t) for c in range(3)) + (a[3],)
                px[xb, y] = tuple(int(b[c]*(1-t)+a[c]*t) for c in range(3)) + (b[3],)
    src = im.copy(); sp = src.load()
    for x in range(w):
        for i in range(band):
            t = 0.5 * (1 - i / band)
            a, b = sp[x, i], sp[x, h-1-i]
            px[x, i] = tuple(int(a[c]*(1-t)+b[c]*t) for c in range(3)) + (a[3],)
            px[x, h-1-i] = tuple(int(b[c]*(1-t)+a[c]*t) for c in range(3)) + (b[3],)
    return im

# --- ground tiles grouped by biome ---
groups = {}
for p in glob.glob(os.path.join(ROOT, "btv_tile_*_v05.png")):
    name = os.path.basename(p)
    if "_detail_" in name or "_wash_" in name:
        continue
    biome = re.sub(r"_[a-h]_v05\.png$", "", name)
    groups.setdefault(biome, []).append(p)

tiles = 0
for biome, paths in sorted(groups.items()):
    means = {p: lum(Image.open(p).convert("RGBA").getdata()) for p in paths}
    target = statistics.median(means.values())
    for p in paths:
        im = Image.open(p).convert("RGBA")
        # normalize toward biome median, capped so identity survives
        f = max(0.82, min(1.22, target / max(means[p], 1.0))) if means[p] else 1.0
        im = grade(im, bright=f, contrast=0.84, sat=0.88)
        im = wrap_blend(im)
        im.save(p); tiles += 1
print(f"tiles normalized+seamless: {tiles} in {len(groups)} biomes")

# --- detail overlays: quieter ---
details = 0
for p in glob.glob(os.path.join(ROOT, "btv_tile_detail_*_v05.png")):
    im = Image.open(p).convert("RGBA")
    im = grade(im, bright=0.94, contrast=0.8, sat=0.7)
    a = im.getchannel("A").point(lambda v: int(v * 0.62))
    im.putalpha(a); im.save(p); details += 1
print(f"detail overlays quieted: {details}")

# --- hub wash: softer, less muddy ---
for p in glob.glob(os.path.join(ROOT, "btv_tile_hub_wash_v05.png")):
    im = grade(Image.open(p).convert("RGBA"), bright=1.02, contrast=0.78, sat=0.8)
    im.save(p); print("hub wash softened")

# --- props: one warm muted family ---
prop_grade = {
    "btv_prop_merchant_stall_v05.png": (0.94, 0.9, 0.68),
    "btv_prop_fence_v05.png": (0.96, 0.9, 0.82),
    "btv_prop_crates_v05.png": (1.0, 0.92, 0.85),
    "btv_prop_barrels_v05.png": (1.0, 0.92, 0.85),
    "btv_prop_lantern_post_v05.png": (1.0, 0.92, 0.85),
    "btv_prop_hub_house_a_v05.png": (0.98, 0.9, 0.82),
    "btv_prop_hub_house_b_v05.png": (0.98, 0.9, 0.82),
    "btv_prop_well_v05.png": (1.0, 0.92, 0.85),
    "btv_prop_ash_shrine_v05.png": (0.98, 0.9, 0.85),
    "btv_prop_brazier_v05.png": (0.98, 0.9, 0.88),
}
for name, (b, c, s) in prop_grade.items():
    p = os.path.join(ROOT, name)
    if os.path.exists(p):
        grade(Image.open(p).convert("RGBA"), b, c, s).save(p)
        print("prop graded:", name)
print("DONE")
