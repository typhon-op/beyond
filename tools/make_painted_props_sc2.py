#!/usr/bin/env python3
"""Screenshot cycle 2 art: painted stalls/forge/bridge props (v04, 4x v01
footprint), premium skill icons, minimap parchment overlay, and ember
ground desaturate/dechecker (v05 ember variants rebuilt muted from v04).
Original procedural painting, supersampled; deterministic; rerunnable."""
import math, os, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")
UI = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "ui")
SS = 3  # supersample

def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))

def finish(img, w, h, name, root=ROOT):
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(root, name))
    print(name, img.size)

def speckle(d, w, h, rng, n=700, alpha=36):
    for _ in range(n):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.uniform(1, 4)
        c = (0, 0, 0, rng.randint(10, alpha)) if rng.random() < .55 else (255, 244, 220, rng.randint(8, alpha - 8))
        d.ellipse([x - r, y - r, x + r, y + r], fill=c)

def wood(d, box, base, rng, planks=5, vertical=False):
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=base + (255,))
    for i in range(planks + 1):
        t = i / planks
        if vertical:
            x = x0 + (x1 - x0) * t
            d.line([x, y0, x, y1], fill=(30, 18, 10, 190), width=3)
            for _ in range(7):
                gx = x + rng.uniform(3, (x1 - x0) / planks - 3)
                d.line([gx, y0 + 4, gx + rng.uniform(-4, 4), y1 - 4], fill=(0, 0, 0, 46), width=2)
        else:
            y = y0 + (y1 - y0) * t
            d.line([x0, y, x1, y], fill=(30, 18, 10, 190), width=3)
            for _ in range(7):
                gy = y + rng.uniform(3, (y1 - y0) / planks - 3)
                d.line([x0 + 4, gy, x1 - 4, gy + rng.uniform(-4, 4)], fill=(0, 0, 0, 46), width=2)
    d.rectangle([x0, y0, x1, y0 + 7], fill=(255, 226, 180, 52))
    d.rectangle([x0, y1 - 9, x1, y1], fill=(0, 0, 0, 84))

def shadow(d, cx, cy, rx, ry):
    for i in range(5, 0, -1):
        d.ellipse([cx - rx * i / 5, cy - ry * i / 5, cx + rx * i / 5, cy + ry * i / 5],
                  fill=(0, 0, 0, 26))

def stall():
    w, h = 256, 192
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(11)
    W, H = w * SS, h * SS
    shadow(d, W/2, H - 26, 330, 42)
    # posts + counter + crates
    for x in (66, W - 92):
        wood(d, [x, 150, x + 26, H - 34], (92, 60, 36), rng, 1, True)
    wood(d, [52, 330, W - 52, 452], (112, 74, 42), rng, 3)
    wood(d, [40, 308, W - 40, 342], (140, 96, 54), rng, 1)
    # goods: jars, cloth bolts, sacks, lantern
    cols = [(146, 52, 40), (44, 110, 116), (196, 150, 66), (96, 64, 128), (70, 122, 74), (178, 96, 52)]
    for i, c in enumerate(cols):
        x = 96 + i * 104
        d.rounded_rectangle([x, 238, x + 62, 316], 16, fill=c + (255,))
        d.ellipse([x + 8, 226, x + 54, 252], fill=tuple(min(255, v + 42) for v in c) + (255,))
        d.rectangle([x + 8, 262, x + 16, 306], fill=(255, 255, 255, 54))
    for i in range(3):
        x = 120 + i * 190
        d.ellipse([x, 452, x + 118, 532], fill=(150, 122, 84, 255))
        d.ellipse([x + 18, 440, x + 100, 486], fill=(176, 146, 102, 255))
    # striped canopy, scalloped, shaded folds (muted crimson/cream, not candy)
    for i in range(8):
        x0 = 26 + i * (W - 52) / 8; x1 = 26 + (i + 1) * (W - 52) / 8
        c = (128, 46, 40) if i % 2 == 0 else (216, 196, 164)
        d.polygon([(x0 + 34, 58), (x1 + 34, 58), (x1, 196), (x0, 196)], fill=c + (255,))
        d.polygon([(x0 + 34, 58), (x0 + 52, 58), (x0 + 18, 196), (x0, 196)], fill=(255, 240, 210, 42))
        d.polygon([(x1 - 16, 196), (x1, 196), (x1 + 34, 58), (x1 + 18, 58)], fill=(0, 0, 0, 52))
        d.pieslice([x0, 168, x1, 238], 0, 180, fill=c + (255,))
    d.line([60, 58, W - 8, 58], fill=(70, 44, 26, 255), width=12)
    for x in (90, W - 110):  # hanging lanterns
        d.line([x, 196, x, 232], fill=(40, 30, 20, 255), width=5)
        d.ellipse([x - 34, 228, x + 34, 296], fill=(255, 176, 84, 70))
        d.rounded_rectangle([x - 17, 234, x + 17, 288], 8, fill=(255, 196, 96, 255))
        d.rectangle([x - 20, 228, x + 20, 240], fill=(60, 42, 28, 255))
    speckle(d, W, H, rng, 900, 30)
    finish(img, w, h, "btv_prop_merchant_stall_v04.png")

def forge():
    w = h = 192
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(22)
    W = H = w * SS
    shadow(d, W/2, H - 30, 240, 40)
    # stone hearth body with individual stones
    d.polygon([(92, H-36), (120, 210), (W-120, 210), (W-92, H-36)], fill=(74, 70, 68, 255))
    for row in range(6):
        y = 226 + row * 52
        for i in range(5):
            x = 116 + i * 72 + (34 if row % 2 else 0)
            tone = rng.randint(82, 128)
            d.rounded_rectangle([x, y, x + 64, y + 44], 12, fill=(tone, tone - 4, tone - 10, 255))
            d.arc([x + 4, y + 3, x + 60, y + 40], 180, 330, fill=(255, 240, 220, 60), width=4)
    # chimney + hood
    wood(d, [W/2 - 52, 26, W/2 + 52, 150], (88, 84, 82), rng, 3, True)
    d.polygon([(86, 222), (W/2 - 74, 132), (W/2 + 74, 132), (W - 86, 222)], fill=(52, 50, 54, 255))
    d.polygon([(86, 222), (W/2 - 74, 132), (W/2 - 30, 132), (150, 222)], fill=(255, 230, 200, 36))
    # fire mouth: arch, coals, flames, glow
    d.pieslice([W/2 - 118, 252, W/2 + 118, 470], 180, 360, fill=(24, 14, 10, 255))
    d.rectangle([W/2 - 118, 360, W/2 + 118, 500], fill=(24, 14, 10, 255))
    d.ellipse([W/2 - 150, 300, W/2 + 150, 540], fill=(255, 120, 40, 56))
    for i in range(26):
        x, y = W/2 + rng.uniform(-92, 92), rng.uniform(430, 492)
        r = rng.uniform(10, 24)
        d.ellipse([x - r, y - r * .6, x + r, y + r * .6],
                  fill=rng.choice([(255, 150, 50, 255), (232, 92, 30, 255), (70, 44, 36, 255), (255, 205, 110, 255)]))
    for i in range(7):
        x = W/2 + (i - 3) * 30; fh = rng.uniform(86, 150)
        d.polygon([(x - 20, 452), (x, 452 - fh), (x + 20, 452)], fill=(255, 140, 44, 205))
        d.polygon([(x - 10, 452), (x, 452 - fh * .62), (x + 10, 452)], fill=(255, 214, 120, 230))
    # bellows + barrel + tools
    d.polygon([(36, 360), (128, 322), (128, 438), (36, 478)], fill=(128, 84, 50, 255))
    for i in range(4):
        d.line([44, 378 + i * 26, 124, 348 + i * 26], fill=(60, 38, 22, 200), width=6)
    wood(d, [W - 128, 408, W - 44, 530], (104, 70, 42), rng, 3, True)
    d.ellipse([W - 128, 394, W - 44, 428], fill=(70, 52, 38, 255))
    speckle(d, W, H, rng, 800, 32)
    finish(img, w, h, "btv_prop_forge_v04.png")

def anvil():
    w = h = 128
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(33)
    W = H = w * SS
    shadow(d, W/2, H - 24, 140, 26)
    wood(d, [W/2 - 74, 238, W/2 + 74, H - 30], (96, 64, 38), rng, 3, True)  # stump
    d.ellipse([W/2 - 74, 222, W/2 + 74, 262], fill=(150, 112, 72, 255))
    for r in (52, 36, 20):
        d.ellipse([W/2 - r, 242 - r * .22, W/2 + r, 242 + r * .22], outline=(96, 66, 40, 160), width=3)
    steel, dark, lite = (126, 134, 144), (66, 72, 82), (206, 216, 228)
    d.polygon([(W/2 - 58, 238), (W/2 + 58, 238), (W/2 + 40, 196), (W/2 - 40, 196)], fill=dark + (255,))
    d.polygon([(52, 196), (W - 96, 196), (W - 30, 158), (W - 96, 128), (86, 128), (40, 160)], fill=steel + (255,))
    d.polygon([(52, 196), (W - 96, 196), (W - 88, 176), (62, 176)], fill=dark + (255,))
    d.polygon([(86, 128), (W - 96, 128), (W - 84, 146), (92, 146)], fill=lite + (255,))
    d.ellipse([W/2 + 52, 138, W/2 + 74, 156], fill=(30, 32, 38, 255))  # hardy hole
    # glowing workpiece + sparks
    d.rounded_rectangle([W/2 - 66, 112, W/2 + 30, 130], 8, fill=(255, 156, 58, 255))
    d.rounded_rectangle([W/2 - 66, 112, W/2 + 30, 120], 6, fill=(255, 222, 150, 255))
    for _ in range(16):
        x, y = W/2 + rng.uniform(-80, 50), rng.uniform(58, 112)
        d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(255, 196, 96, 220))
    speckle(d, W, H, rng, 350, 26)
    finish(img, w, h, "btv_prop_anvil_v04.png")

def bridge_plank(letter, seed):
    w = h = 128
    img = Image.new("RGBA", (w * SS, h * SS), (96, 68, 44, 255))
    d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(seed)
    W = H = w * SS
    # horizontal deck planks, weathered gray-brown, gaps, nails, worn center
    for i in range(4):
        y0 = i * H / 4
        tone = rng.randint(-14, 14)
        wood(d, [0, y0, W, y0 + H / 4], (104 + tone, 76 + tone, 50 + tone), rng, 1)
        d.rectangle([0, y0 + H / 4 - 7, W, y0 + H / 4], fill=(18, 12, 8, 220))
        for x in (26, W - 26):
            d.ellipse([x - 7, y0 + H / 8 - 7, x + 7, y0 + H / 8 + 7], fill=(52, 50, 54, 255))
            d.ellipse([x - 3, y0 + H / 8 - 4, x + 2, y0 + H / 8 + 1], fill=(190, 196, 204, 200))
    d.ellipse([-60, H/2 - 70, W + 60, H/2 + 70], fill=(226, 204, 168, 13))  # foot-worn sheen
    speckle(d, W, H, rng, 900, 34)
    finish(img, w, h, f"btv_tile_bridge_plank_{letter}_v04.png")

def bridge_rail():
    w = h = 128
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(44)
    W = H = w * SS
    shadow(d, W/2, H - 18, 170, 20)
    for x in (36, W - 72):  # posts with iron caps
        wood(d, [x, 92, x + 36, H - 22], (88, 60, 38), rng, 1, True)
        d.polygon([(x - 6, 96), (x + 18, 62), (x + 42, 96)], fill=(58, 60, 66, 255))
    wood(d, [8, 104, W - 8, 140], (118, 84, 52), rng, 1)   # top rail
    wood(d, [8, 224, W - 8, 254], (100, 70, 44), rng, 1)   # mid rail
    # sagging chain between posts
    pts = [(72 + i * (W - 144) / 24, 150 + math.sin(i / 24 * math.pi) * 44) for i in range(25)]
    d.line(pts, fill=(44, 46, 52, 255), width=10)
    for x, y in pts[::2]:
        d.ellipse([x - 10, y - 7, x + 10, y + 7], outline=(150, 158, 168, 255), width=5)
    speckle(d, W, H, rng, 300, 26)
    finish(img, w, h, "btv_prop_bridge_rail_v04.png")

def bridge_gate():
    w = h = 256
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(55)
    W = H = w * SS
    shadow(d, W/2, H - 28, 320, 38)
    for x in (70, W - 150):  # stone pillars
        for row in range(7):
            y = 170 + row * 72
            tone = rng.randint(86, 124)
            d.rounded_rectangle([x, y, x + 80, y + 64], 10, fill=(tone, tone - 4, tone - 12, 255))
        d.polygon([(x - 14, 176), (x + 40, 104), (x + 94, 176)], fill=(64, 62, 66, 255))
        d.ellipse([x + 18, 196, x + 62, 252], fill=(255, 176, 84, 64))  # lantern glow
        d.rounded_rectangle([x + 28, 204, x + 52, 246], 6, fill=(255, 200, 104, 255))
    wood(d, [40, 132, W - 40, 182], (96, 66, 40), rng, 1)  # lintel beam
    # hanging chain curtain
    for i in range(9):
        x = 190 + i * 48
        pts = [(x + math.sin(j / 3 + i) * 5, 182 + j * 34) for j in range(13)]
        d.line(pts, fill=(48, 50, 56, 255), width=8)
        for px, py in pts[::2]:
            d.ellipse([px - 9, py - 6, px + 9, py + 6], outline=(156, 164, 174, 255), width=4)
    d.ellipse([W/2 - 34, 84, W/2 + 34, 152], fill=(52, 54, 60, 255))  # seal medallion
    d.ellipse([W/2 - 22, 96, W/2 + 22, 140], outline=(242, 181, 68, 255), width=6)
    d.polygon([(W/2, 104), (W/2 + 12, 118), (W/2, 132), (W/2 - 12, 118)], fill=(111, 199, 232, 255))
    speckle(d, W, H, rng, 700, 30)
    finish(img, w, h, "btv_prop_bridge_gate_v04.png")

def chain_anchor():
    w = h = 128
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(66)
    W = H = w * SS
    shadow(d, W/2, H - 22, 130, 24)
    # stone plinth + iron ring + taut chain upward (weakness target reads clearly)
    for row in range(3):
        y = 252 + row * 40
        for i in range(3):
            tone = rng.randint(84, 122)
            d.rounded_rectangle([62 + i * 88 + (row % 2) * 30, y, 142 + i * 88 + (row % 2) * 30, y + 34],
                                9, fill=(tone, tone - 4, tone - 12, 255))
    d.polygon([(W/2 - 44, 262), (W/2 + 44, 262), (W/2 + 26, 196), (W/2 - 26, 196)], fill=(58, 60, 66, 255))
    d.ellipse([W/2 - 62, 104, W/2 + 62, 228], outline=(70, 74, 82, 255), width=26)
    d.arc([W/2 - 62, 104, W/2 + 62, 228], 140, 300, fill=(198, 206, 216, 255), width=10)
    for i in range(5):  # chain links rising out of frame
        y = 108 - i * 30
        d.ellipse([W/2 - 17, y - 24, W/2 + 17, y + 24], outline=(128, 136, 146, 255), width=9)
    d.ellipse([W/2 - 15, 150, W/2 + 15, 182], fill=(242, 181, 68, 255))  # gold pin = hit me
    speckle(d, W, H, rng, 320, 26)
    finish(img, w, h, "btv_prop_chain_anchor_v04.png")

def skill_icon(name, draw_fn, glow):
    w = h = 128
    img = canvas(w, h); d = ImageDraw.Draw(img, "RGBA")
    W = H = w * SS
    d.ellipse([34, 34, W - 34, H - 34], fill=glow + (52,))
    d.ellipse([64, 64, W - 64, H - 64], fill=(16, 18, 24, 235))
    d.ellipse([64, 64, W - 64, H - 64], outline=(196, 127, 66, 255), width=7)
    d.arc([76, 76, W - 76, H - 76], 130, 300, fill=(242, 181, 68, 220), width=5)
    draw_fn(d, W, H)
    finish(img, w, h, f"btv_icon_skill_{name}_v04.png")

def icons():
    gold, steel, lite = (242, 181, 68, 255), (170, 180, 192, 255), (232, 238, 246, 255)
    def sword(d, W, H):
        d.polygon([(W/2 + 66, 92), (W/2 + 92, 118), (W/2 - 52, 262), (W/2 - 78, 236)], fill=steel)
        d.line([W/2 + 66, 100, W/2 - 58, 248], fill=lite, width=7)
        d.line([W/2 - 104, 210, W/2 - 30, 284], fill=gold, width=17)
        d.line([W/2 - 66, 256, W/2 - 108, 298], fill=(110, 72, 40, 255), width=19)
        d.ellipse([W/2 - 128, 286, W/2 - 96, 318], fill=gold)
    def magic(d, W, H):
        d.line([W/2 - 62, 306, W/2 + 44, 142], fill=(110, 72, 40, 255), width=17)
        d.polygon([(W/2 + 44, 66), (W/2 + 82, 128), (W/2 + 44, 190), (W/2 + 6, 128)], fill=(111, 199, 232, 255))
        d.polygon([(W/2 + 44, 92), (W/2 + 64, 128), (W/2 + 44, 164), (W/2 + 24, 128)], fill=(220, 246, 255, 255))
        for x, y in [(120, 130), (262, 210), (140, 250)]:
            d.polygon([(x, y - 20), (x + 6, y - 6), (x + 20, y), (x + 6, y + 6), (x, y + 20),
                       (x - 6, y + 6), (x - 20, y), (x - 6, y - 6)], fill=gold)
    def pick(d, W, H):
        d.arc([76, 84, W - 76, 268], 195, 345, fill=steel, width=24)
        d.line([W/2, 168, W/2, 318], fill=(110, 72, 40, 255), width=20)
        d.polygon([(W/2 - 42, 300), (W/2 + 6, 252), (W/2 + 52, 300), (W/2 + 30, 330), (W/2 - 20, 330)],
                  fill=(150, 156, 164, 255))
    def axe(d, W, H):
        d.line([W/2 - 56, 318, W/2 + 36, 128], fill=(110, 72, 40, 255), width=20)
        d.polygon([(W/2 + 8, 92), (W/2 + 104, 118), (W/2 + 96, 216), (W/2 + 22, 196)], fill=steel)
        d.arc([W/2 + 30, 104, W/2 + 128, 228], 300, 60, fill=lite, width=9)
        d.ellipse([96, 286, 190, 330], fill=(150, 112, 72, 255))
        d.ellipse([118, 296, 168, 320], outline=(96, 66, 40, 255), width=5)
    def fish(d, W, H):
        d.line([118, 300, 286, 104], fill=(150, 112, 72, 255), width=12)
        d.line([286, 104, 286, 196], fill=(220, 220, 220, 220), width=4)
        d.ellipse([272, 190, 300, 218], fill=gold)
        d.polygon([(104, 262), (196, 214), (262, 262), (196, 310)], fill=(84, 150, 168, 255))
        d.polygon([(104, 262), (64, 226), (64, 298)], fill=(58, 112, 130, 255))
        d.ellipse([224, 250, 242, 268], fill=(10, 16, 20, 255))
        d.arc([148, 232, 232, 292], 300, 60, fill=(200, 236, 246, 255), width=7)
    def smith(d, W, H):
        d.polygon([(96, 238), (268, 238), (310, 206), (268, 182), (122, 182), (84, 210)], fill=steel)
        d.polygon([(150, 238), (234, 238), (220, 282), (164, 282)], fill=(96, 102, 112, 255))
        d.line([W/2 + 62, 92, W/2 - 18, 196], fill=(110, 72, 40, 255), width=19)
        d.rounded_rectangle([W/2 + 30, 66, W/2 + 112, 122], 10, fill=(120, 126, 136, 255))
        for x, y in [(150, 150), (196, 128), (120, 196)]:
            d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=(255, 186, 92, 255))
    def carve(d, W, H):
        d.polygon([(W/2, 84), (W/2 + 76, 168), (W/2, 316), (W/2 - 76, 168)], fill=(150, 110, 220, 255))
        d.polygon([(W/2, 84), (W/2 + 76, 168), (W/2, 190), (W/2 - 76, 168)], fill=(196, 164, 246, 255))
        d.line([W/2, 84, W/2, 316], fill=(240, 230, 255, 220), width=6)
        d.line([104, 306, 176, 214], fill=steel, width=15)
        d.line([84, 326, 112, 292], fill=(110, 72, 40, 255), width=19)
    def cook(d, W, H):
        d.ellipse([104, 196, W - 104, 322], fill=(70, 72, 78, 255))
        d.ellipse([104, 182, W - 104, 232], fill=(196, 120, 58, 255))
        d.ellipse([140, 192, 196, 214], fill=(232, 164, 92, 255))
        d.arc([88, 176, 150, 268], 90, 270, fill=steel, width=11)
        d.arc([W - 150, 176, W - 88, 268], 270, 90, fill=steel, width=11)
        for x in (150, 192, 234):
            pts = [(x + math.sin(j / 2.2) * 13, 168 - j * 17) for j in range(6)]
            d.line(pts, fill=(226, 232, 238, 190), width=9)
    def spell(d, W, H):
        d.polygon([(104, 120), (W/2, 96), (W/2, 306), (104, 282)], fill=(232, 220, 196, 255))
        d.polygon([(W - 104, 120), (W/2, 96), (W/2, 306), (W - 104, 282)], fill=(214, 200, 172, 255))
        d.polygon([(92, 108), (104, 120), (104, 282), (92, 294)], fill=(96, 52, 110, 255))
        d.polygon([(W - 92, 108), (W - 104, 120), (W - 104, 282), (W - 92, 294)], fill=(96, 52, 110, 255))
        d.ellipse([W/2 - 46, 142, W/2 + 46, 234], outline=(150, 110, 220, 255), width=8)
        d.polygon([(W/2, 156), (W/2 + 16, 188), (W/2, 220), (W/2 - 16, 188)], fill=(111, 199, 232, 255))
        for i in range(3):
            d.line([122, 244 + i * 20, W/2 - 18, 232 + i * 20], fill=(120, 104, 84, 200), width=6)
            d.line([W/2 + 18, 232 + i * 20, W - 122, 244 + i * 20], fill=(120, 104, 84, 200), width=6)
    for name, fn, glow in [("melee", sword, (224, 123, 57)), ("magic", magic, (111, 199, 232)),
                           ("mining", pick, (185, 196, 204)), ("woodcutting", axe, (110, 168, 96)),
                           ("fishing", fish, (84, 180, 196)), ("smithing", smith, (255, 150, 60)),
                           ("carving", carve, (182, 120, 232)), ("cooking", cook, (232, 164, 92)),
                           ("spellbinding", spell, (150, 110, 220))]:
        skill_icon(name, fn, glow)

def minimap_parchment():
    w, h = 448, 354
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA"); rng = random.Random(77)
    speckle(d, w, h, rng, 2600, 44)
    for _ in range(46):  # contour strokes
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        pts = [(x + j * 16, y + math.sin(j / 2 + x) * 9) for j in range(6)]
        d.line(pts, fill=(58, 44, 30, 52), width=2)
    # vignette
    for i in range(26):
        d.rectangle([i, i, w - i, h - i], outline=(8, 8, 12, 7))
    # compass rose top-right
    cx, cy = w - 44, 44
    for ang in range(0, 360, 45):
        r = 30 if ang % 90 == 0 else 19
        d.line([cx, cy, cx + math.cos(math.radians(ang)) * r, cy + math.sin(math.radians(ang)) * r],
               fill=(242, 181, 68, 200), width=3)
    d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=(242, 181, 68, 255))
    img.save(os.path.join(UI, "minimap_parchment_sc2.png"))
    print("minimap_parchment_sc2.png", img.size)

def ember_desaturate():
    """Rebuild ember_rock + scorched_ground v05 variants muted: saturation
    ~45%, brightness down, variants cross-blended toward a common base so
    adjacent tiles stop reading as a saturated checkerboard."""
    for biome in ("ember_rock", "scorched_ground"):
        bases = []
        for v in "abc":
            p = os.path.join(ROOT, f"btv_tile_{biome}_{v}_v04.png")
            if os.path.exists(p):
                bases.append(Image.open(p).convert("RGB"))
        if not bases:
            continue
        common = bases[0].copy()
        for b in bases[1:]:
            common = Image.blend(common, b, 0.5)
        for i, letter in enumerate("abcdefgh"):
            rng = random.Random(hash((biome, letter, "sc2")) & 0xFFFFFFFF)
            img = bases[i % len(bases)].copy()
            if i & 1: img = img.transpose(Image.FLIP_LEFT_RIGHT)
            if i & 2: img = img.transpose(Image.FLIP_TOP_BOTTOM)
            if i >= 4: img = img.rotate(90 * (i - 3), expand=False)
            img = Image.blend(img, common, 0.42)                    # dechecker
            img = ImageEnhance.Color(img).enhance(0.46)             # desaturate
            img = ImageEnhance.Brightness(img).enhance(0.82)
            img = ImageEnhance.Contrast(img).enhance(0.92)
            img = img.filter(ImageFilter.GaussianBlur(0.7))
            d = ImageDraw.Draw(img, "RGBA")
            for _ in range(500):  # ash speckle, sparse muted glow flecks only
                x, y, r = rng.uniform(0, 128), rng.uniform(0, 128), rng.uniform(0.6, 2.0)
                c = (0, 0, 0, rng.randint(16, 44)) if rng.random() < .6 else (255, 244, 220, rng.randint(10, 30))
                d.ellipse([x - r, y - r, x + r, y + r], fill=c)
            for _ in range(rng.randint(2, 5)):
                x, y, r = rng.uniform(0, 128), rng.uniform(0, 128), rng.uniform(1, 2.2)
                d.ellipse([x - r * 2.2, y - r * 2.2, x + r * 2.2, y + r * 2.2], fill=(214, 116, 52, 30))
                d.ellipse([x - r, y - r, x + r, y + r], fill=(214, 116, 52, 130))
            # seamless wrap blend (same approach as v05 maker)
            w, h = img.size
            wrap = Image.new("RGB", (w, h))
            wrap.paste(img, (-w // 2, -h // 2)); wrap.paste(img, (w // 2, -h // 2))
            wrap.paste(img, (-w // 2, h // 2)); wrap.paste(img, (w // 2, h // 2))
            mask = Image.new("L", (w, h), 0); px = mask.load()
            for y in range(h):
                for x in range(w):
                    dd = min(x, y, w - 1 - x, h - 1 - y)
                    if dd < 18:
                        px[x, y] = int(200 * (1 - dd / 18))
            img = Image.composite(wrap.filter(ImageFilter.GaussianBlur(2)), img, mask)
            img.save(os.path.join(ROOT, f"btv_tile_{biome}_{letter}_v05.png"))
        print(biome, "v05 muted x8")

if __name__ == "__main__":
    stall(); forge(); anvil()
    bridge_plank("a", 101); bridge_plank("b", 202)
    bridge_rail(); bridge_gate(); chain_anchor()
    icons(); minimap_parchment(); ember_desaturate()
