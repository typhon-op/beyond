#!/usr/bin/env python3
"""VF3 world dressing assets - original procedural-painted, VF2 mood lessons only.
Worn path strip, ash shrine landmark, fog puff, stone brazier, stone-bronze panel."""
import math, random
from PIL import Image, ImageDraw, ImageFilter
random.seed(31337)
OUT = "game/assets/sprites/"

def save(im, name):
    im.save(OUT + name); print(name, im.size)

# --- worn path: soft elongated lighter dirt strip, alpha feathered ---
w, h = 512, 160
im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i in range(2600):
    x = random.gauss(w/2, w*0.30); y = random.gauss(h/2, h*0.26)
    if not (0 <= x < w and 0 <= y < h): continue
    edge = 1.0 - abs(x-w/2)/(w/2); edge *= 1.0 - abs(y-h/2)/(h/2)
    if edge <= 0: continue
    tone = random.choice([(168,146,116),(150,128,98),(182,160,128),(132,112,86),(120,104,84)])
    r = random.uniform(2, 9)
    d.ellipse([x-r, y-r*0.55, x+r, y+r*0.55], fill=tone + (int(150*edge),))
for i in range(240):  # pebbles / dark worn spots
    x = random.gauss(w/2, w*0.28); y = random.gauss(h/2, h*0.24)
    if 0 <= x < w and 0 <= y < h:
        r = random.uniform(1, 3.5)
        d.ellipse([x-r, y-r, x+r, y+r], fill=random.choice([(84,72,58,140),(196,176,142,130),(66,58,48,150)]))
save(im.filter(ImageFilter.GaussianBlur(2.2)), "btv_fx_worn_path_v05.png")

# --- fog puff: soft cool mist ---
w = h = 384
im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i in range(90):
    x = random.gauss(w/2, w*0.24); y = random.gauss(h/2, h*0.20)
    r = random.uniform(28, 86)
    d.ellipse([x-r, y-r*0.45, x+r, y+r*0.45], fill=(196, 208, 220, random.randint(7, 20)))
save(im.filter(ImageFilter.GaussianBlur(16)), "btv_fx_fog_puff_v05.png")

# --- ash shrine landmark: stone obelisk, veil-crack medallion, candles ---
w, h = 192, 256
im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
# stepped base
for i, (bw, y0, y1, col) in enumerate([(150,228,250,(74,68,62)),(122,208,232,(88,80,70)),(94,190,212,(100,90,76))]):
    d.polygon([(w/2-bw/2,y1),(w/2-bw/2+12,y0),(w/2+bw/2-12,y0),(w/2+bw/2,y1)], fill=col+(255,), outline=(40,36,32,255))
# obelisk tapered, 3/4 shading
d.polygon([(72,196),(84,52),(96,34),(108,52),(120,196)], fill=(104,96,84,255), outline=(38,34,30,255))
d.polygon([(96,34),(108,52),(120,196),(96,196)], fill=(78,70,60,255))
d.polygon([(84,52),(96,34),(96,196),(72,196)], fill=(118,108,92,255))
for i in range(500):  # stone speckle
    x = random.uniform(70,122); y = random.uniform(48,196)
    d.point((x,y), fill=random.choice([(60,54,46,160),(140,128,106,140),(88,80,66,150)]))
# cracks
for sx, sy in [(88,70),(104,96),(90,140)]:
    pts=[(sx,sy)]
    for k in range(5): pts.append((pts[-1][0]+random.uniform(-6,6), pts[-1][1]+random.uniform(8,16)))
    d.line(pts, fill=(44,40,34,220), width=2)
# bronze medallion + glowing veil crack
d.ellipse([76,86,116,126], fill=(122,84,44,255), outline=(196,148,78,255), width=4)
d.ellipse([84,94,108,118], fill=(46,42,44,255))
d.line([(96,96),(92,104),(99,108),(94,116)], fill=(150,205,255,255), width=3)
d.line([(96,96),(92,104),(99,108),(94,116)], fill=(230,245,255,255), width=1)
# side pillars + candles
for px in (38, 146):
    d.rectangle([px,150,px+14,214], fill=(92,82,68,255), outline=(40,36,32,255))
    d.rectangle([px-3,140,px+17,152], fill=(110,98,80,255), outline=(40,36,32,255))
    d.ellipse([px+2,124,px+12,142], fill=(255,176,84,255))
    d.ellipse([px+5,128,px+9,139], fill=(255,232,170,255))
for cx in (58, 74, 116, 130):  # candle cluster at base
    d.rectangle([cx,222,cx+6,236], fill=(214,200,172,255))
    d.ellipse([cx+1,212,cx+6,223], fill=(255,186,92,255))
save(im, "btv_prop_ash_shrine_v05.png")

# --- stone brazier: bowl, legs, ember flame ---
w, h = 128, 144
im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for lx in (38, 60, 84):
    d.polygon([(lx,92),(lx+8,92),(lx+14,136),(lx+4,136)], fill=(52,48,46,255), outline=(28,26,24,255))
d.polygon([(18,66),(110,66),(94,98),(34,98)], fill=(84,76,68,255), outline=(36,32,28,255))
d.polygon([(64,66),(110,66),(94,98),(64,98)], fill=(64,58,52,255))
d.ellipse([16,54,112,76], fill=(58,50,44,255), outline=(150,104,58,255), width=3)
d.ellipse([26,58,102,72], fill=(255,120,40,255))
for i in range(46):
    x=random.uniform(32,96); y=random.uniform(58,70); r=random.uniform(2,6)
    d.ellipse([x-r,y-r*0.6,x+r,y+r*0.6], fill=random.choice([(255,170,60,255),(255,90,30,255),(255,220,130,255),(120,40,20,255)]))
for fx, fh, col in [(64,52,(255,130,44,235)),(50,38,(255,164,64,225)),(78,40,(255,150,52,225)),(64,34,(255,224,150,245))]:
    d.polygon([(fx-13,62),(fx,62-fh),(fx+13,62)], fill=col)
save(im.filter(ImageFilter.GaussianBlur(0.7)), "btv_prop_brazier_v05.png")

# --- stone-bronze panel texture (nine-patch) ---
w = h = 256
im = Image.new("RGBA", (w, h), (26, 27, 32, 242)); d = ImageDraw.Draw(im)
for i in range(5200):
    x, y = random.uniform(0,w), random.uniform(0,h)
    d.point((x,y), fill=random.choice([(38,40,48,255),(20,21,26,255),(48,46,44,255),(34,32,30,255)]))
for i in range(26):  # faint stone cracks
    x, y = random.uniform(20,w-20), random.uniform(20,h-20)
    pts=[(x,y)]
    for k in range(4): pts.append((pts[-1][0]+random.uniform(-18,18), pts[-1][1]+random.uniform(-10,10)))
    d.line(pts, fill=(14,15,18,190), width=1)
d.rectangle([2,2,w-3,h-3], outline=(150,104,58,255), width=5)
d.rectangle([10,10,w-11,h-11], outline=(196,148,78,255), width=2)
d.rectangle([16,16,w-17,h-17], outline=(90,62,36,255), width=2)
for cx, cy in [(16,16),(w-16,16),(16,h-16),(w-16,h-16)]:  # corner rivets
    d.ellipse([cx-6,cy-6,cx+6,cy+6], fill=(168,116,64,255), outline=(70,48,28,255), width=2)
    d.ellipse([cx-2,cy-2,cx+2,cy+2], fill=(230,190,120,255))
save(im, "btv_ui_panel_stone_bronze_v05.png")
print("done")
