#!/usr/bin/env python3
"""Alpha-fringe cleanup for premium v04 sprites/portraits (local only).
Silhouette-fill matting leaves a 1px semi-transparent halo of background
colour. Fix: erode alpha 1px (MinFilter 3), feather 0.6px, and bleed
interior RGB into edge pixels so linear filtering blends to subject colour,
not background. Run ONCE per regenerated sheet (erosion is not idempotent);
re-running on already-clean art shaves another pixel."""
import glob, os
from PIL import Image, ImageFilter

ROOT = os.path.expanduser("~/workspace/graphic-design-office/game/assets")
files = sorted(glob.glob(f"{ROOT}/sprites/*_v04.png") + glob.glob(f"{ROOT}/ui/*_v04.png"))

def fringe_metric(im):
    a = im.getchannel("A")
    edge = [p for p in a.getdata() if 8 < p < 247]
    return len(edge)

before = after = changed = 0
for f in files:
    im = Image.open(f).convert("RGBA")
    if im.getchannel("A").getextrema()[0] > 250:
        continue  # fully opaque (tiles/title): no fringe possible
    before += fringe_metric(im)
    r, g, b, a = im.split()
    a2 = a.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.6))
    # colour bleed: blur RGB, composite blurred colour only where alpha is partial
    blurred = Image.merge("RGB", (r, g, b)).filter(ImageFilter.GaussianBlur(2))
    edge_mask = a2.point(lambda v: 255 if 8 < v < 247 else 0)
    rgb = Image.composite(blurred, Image.merge("RGB", (r, g, b)), edge_mask)
    out = rgb.convert("RGBA"); out.putalpha(a2)
    after += fringe_metric(out)
    out.save(f); changed += 1
print(f"defringed {changed}/{len(files)} v04 images; semi-transparent edge px {before} -> {after}")
