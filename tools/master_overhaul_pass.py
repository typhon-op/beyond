#!/usr/bin/env python3
"""Master visual overhaul (Lucas 2026-12-29): fix at asset source.
Root causes: tile families with mismatched luminance/contrast + hard tile
edges (checker/seams/grey strip), pale hard-alpha rock/node silhouettes
(white jagged structures, not missing textures), flat sticker vegetation,
mixed prop grades. Original assets only, graded in place."""
from PIL import Image, ImageFilter
import glob, os
S = 'game/assets/sprites/'
count = 0

def save(im, p):
    global count
    im.save(p); count += 1

def mean_lum(im):
    px = im.load(); tot = 0.0; n = 0
    for y in range(0, im.height, 4):
        for x in range(0, im.width, 4):
            r, g, b, a = px[x, y]
            if a > 10:
                tot += .299*r + .587*g + .114*b; n += 1
    return tot / max(n, 1)

def grade(p, mul=1.0, warm=(1, 1, 1), desat=0.0, contrast=1.0,
          hi_cap=None, feather=0.0, base_shade=0.0):
    if not os.path.exists(p):
        return None
    im = Image.open(p).convert('RGBA')
    mean = mean_lum(im)
    px = im.load()
    for y in range(im.height):
        shade = 1.0 - base_shade * (y / max(im.height - 1, 1))
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = .299*r + .587*g + .114*b
            # contrast compression toward mean kills checker/seam contrast
            f = (mean + (lum - mean) * contrast) / max(lum, 1.0)
            r, g, b = r*f, g*f, b*f
            if hi_cap is not None:  # pale highlights -> warm stone, no white
                lum2 = .299*r + .587*g + .114*b
                if lum2 > hi_cap:
                    f2 = (hi_cap + (lum2 - hi_cap) * 0.35) / lum2
                    r, g, b = r*f2, g*f2, b*f2
            lum3 = .299*r + .587*g + .114*b
            r, g, b = [c + (lum3 - c) * desat for c in (r, g, b)]
            px[x, y] = tuple(max(0, min(255, int(c*mul*w*shade)))
                             for c, w in zip((r, g, b), warm)) + (a,)
    if feather:
        im.putalpha(im.split()[3].filter(ImageFilter.GaussianBlur(feather)))
    save(im, p)
    return im

def wrap_blend(p, band=8):
    """Blend opposite edges so tiles repeat without hard seams."""
    im = Image.open(p).convert('RGBA'); px = im.load()
    w, h = im.size
    for i in range(band):
        t = 0.5 * (1.0 - i / band)
        for y in range(h):
            for xa, xb in ((i, w-1-i),):
                pa, pb = px[xa, y], px[xb, y]
                if pa[3] > 10 and pb[3] > 10:
                    px[xa, y] = tuple(int(pa[c]*(1-t)+pb[c]*t) for c in range(3)) + (pa[3],)
                    px[xb, y] = tuple(int(pb[c]*(1-t)+pa[c]*t) for c in range(3)) + (pb[3],)
        for x in range(w):
            pa, pb = px[x, i], px[x, h-1-i]
            if pa[3] > 10 and pb[3] > 10:
                px[x, i] = tuple(int(pa[c]*(1-t)+pb[c]*t) for c in range(3)) + (pa[3],)
                px[x, h-1-i] = tuple(int(pb[c]*(1-t)+pa[c]*t) for c in range(3)) + (pb[3],)
    save(im, p)

# 1) ALL ground tiles: one luminance/contrast family, seamless edges
for p in glob.glob(S + 'btv_tile_*_v05.png') + glob.glob(S + 'btv_tile_ash_ground_*_v01.png') \
        + glob.glob(S + 'btv_tile_scorched_ground_*_v01.png'):
    grade(p, warm=(1.03, 0.99, 0.94), desat=0.10, contrast=0.68)
    wrap_blend(p)
grade(S + 'btv_mx_tile_path_v04.png', mul=0.94, warm=(1.03, .99, .94), desat=.12, contrast=0.7)
wrap_blend(S + 'btv_mx_tile_path_v04.png')
for p in glob.glob(S + 'btv_tile_detail_*_v05.png'):
    grade(p, mul=0.92, desat=0.2, contrast=0.8)

# 2) white jagged structures: rocks/nodes/signpost -> warm stone, soft alpha
for n in ['veg_rock_v05', 'iron_node_v01', 'iron_node_rich_v01', 'salt_deposit_v01',
          'frost_iron_node_v01', 'ice_crystal_v01', 'salted_copper_node_v01',
          'sandglass_node_v01', 'storm_ore_node_v01', 'void_node_v01', 'ash_tree_v01']:
    grade(S + 'btv_prop_' + n + '.png', mul=0.92, warm=(1.07, 1.0, 0.90),
          desat=0.18, contrast=0.85, hi_cap=118, feather=1.0, base_shade=0.22)
grade(S + 'btv_mx_prop_signpost_v01.png', mul=0.9, warm=(1.07, .99, .88),
      desat=.12, hi_cap=125, feather=0.8, base_shade=0.18)

# 3) vegetation: no flat stickers — feather, base shade, muted grade
for n in ['bush', 'moss', 'grass_a', 'grass_b', 'flowers']:
    grade(S + f'btv_prop_veg_{n}_v05.png', mul=0.94, warm=(0.97, 1.0, 0.95),
          desat=0.16, contrast=0.88, feather=1.1, base_shade=0.26)

# 4) market/props: one warm muted family
for n in ['merchant_stall_v05', 'merchant_stall_v04', 'barrels_v05', 'crates_v05',
          'fence_v05', 'lantern_post_v05', 'hub_house_a_v05', 'hub_house_b_v05']:
    grade(S + 'btv_prop_' + n + '.png', mul=0.96, warm=(1.04, 1.0, 0.94),
          desat=0.10, contrast=0.9, hi_cap=170, feather=0.6, base_shade=0.10)

print('master overhaul asset pass done, files graded:', count)
